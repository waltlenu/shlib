// render.go - Render Go templates with optional input values.
//
// A standalone CLI tool that takes a Go template file (.gotmpl),
// optionally applies input values from a JSON file and/or key=value
// arguments, and writes the rendered output to a file or stdout.
//
// Usage:
//
//	go run ./hack/render.go -t <template> -o <output> [options] [key=value ...]
//
// See -h for full help.
package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	htmltemplate "html/template"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
	"text/template"
	"time"
)

// ---------------------------------------------------------------------
// ANSI color constants
// ---------------------------------------------------------------------

const (
	colorReset  = "\033[0m"
	colorRed    = "\033[31m"
	colorGreen  = "\033[32m"
	colorYellow = "\033[33m"
	colorCyan   = "\033[36m"
	colorBold   = "\033[1m"
)

// ---------------------------------------------------------------------
// config holds parsed CLI arguments.
// ---------------------------------------------------------------------

type config struct {
	templatePath string   // path to the .gotmpl file
	outputPath   string   // output file path, or "-" for stdout
	valuesPath   string   // optional path to JSON values file
	kvPairs      []string // positional key=value arguments
	noColor      bool     // disable colorized output
}

// ---------------------------------------------------------------------
// Color and output helpers
//
// All status messages go to stderr so that stdout is reserved
// exclusively for rendered template content (when using -o -).
// ---------------------------------------------------------------------

// useColor reports whether colorized output should be used.
// It respects the NO_COLOR env var (https://no-color.org), the
// -no-color flag, and whether stderr is a terminal.
func useColor(noColorFlag bool) bool {
	if noColorFlag {
		return false
	}
	if _, ok := os.LookupEnv("NO_COLOR"); ok {
		return false
	}
	info, err := os.Stderr.Stat()
	if err != nil {
		return false
	}
	return info.Mode()&os.ModeCharDevice != 0
}

// colorize wraps msg in the given ANSI color code if color is enabled.
func colorize(color, msg string, enabled bool) string {
	if !enabled {
		return msg
	}
	return color + msg + colorReset
}

// printInfo prints a green status message to stderr.
func printInfo(msg string, color bool) {
	prefix := colorize(colorGreen, "[ok]", color)
	fmt.Fprintf(os.Stderr, "%s %s\n", prefix, msg)
}

// printWarn prints a yellow warning message to stderr.
func printWarn(msg string, color bool) {
	prefix := colorize(colorYellow, "[warn]", color)
	fmt.Fprintf(os.Stderr, "%s %s\n", prefix, msg)
}

// printError prints a red error message to stderr.
func printError(msg string, color bool) {
	prefix := colorize(colorRed, "[error]", color)
	fmt.Fprintf(os.Stderr, "%s %s\n", prefix, msg)
}

// ---------------------------------------------------------------------
// Template helper functions
//
// These are registered in every template via FuncMap so they can be
// used in pipelines, e.g. {{ .name | upper }}.
// ---------------------------------------------------------------------

// templateFuncs returns the custom function map for templates.
// The map is returned as map[string]any so it can be passed to either
// text/template or html/template (both accept this type via
// conversion). data is passed through so that included files are
// rendered as templates with the same values and helpers.
func templateFuncs(data map[string]any) map[string]any {
	var funcs map[string]any
	funcs = map[string]any{
		// --- string helpers ---

		// upper converts a string to uppercase.
		"upper": strings.ToUpper,

		// lower converts a string to lowercase.
		"lower": strings.ToLower,

		// title capitalizes the first rune of a string.
		// Usage: {{ .name | title }}
		"title": func(s string) string {
			if s == "" {
				return s
			}
			return strings.ToUpper(s[:1]) + s[1:]
		},

		// trim removes leading and trailing whitespace.
		"trim": strings.TrimSpace,

		// join joins a slice of strings with a separator.
		// Usage: {{ join .items ", " }}
		"join": strings.Join,

		// split splits s on sep into a slice of strings.
		// Usage: {{ range split .csv "," }}{{ . }}{{ end }}
		"split": strings.Split,

		// hasPrefix reports whether s begins with prefix.
		// Usage: {{ if hasPrefix .path "src/" }}...{{ end }}
		"hasPrefix": strings.HasPrefix,

		// hasSuffix reports whether s ends with suffix.
		// Usage: {{ if hasSuffix .name ".bash" }}...{{ end }}
		"hasSuffix": strings.HasSuffix,

		// trimPrefix removes prefix from s if present.
		// Usage: {{ trimPrefix .path "src/" }}
		"trimPrefix": strings.TrimPrefix,

		// trimSuffix removes suffix from s if present.
		// Usage: {{ trimSuffix .name ".bash" }}
		"trimSuffix": strings.TrimSuffix,

		// replace performs string substitution.
		// Usage: {{ replace "foo.bash" ".bash" ".man" }}
		"replace": strings.ReplaceAll,

		// repeat returns s repeated n times.
		// Usage: {{ repeat "=" 40 }}
		"repeat": strings.Repeat,

		// indent prepends n spaces to every non-empty line of s.
		// Pipe-friendly: the string is the last argument.
		// Usage: {{ .body | indent 4 }}
		"indent": indentLines,

		// nindent is indent with a leading newline — useful when the
		// trigger point is at the end of a line.
		// Usage: body:{{ .body | nindent 2 }}
		"nindent": func(n int, s string) string { return "\n" + indentLines(n, s) },

		// --- markdown/HTML helpers ---

		// anchor converts a heading to a GitHub-flavored markdown
		// anchor slug: lowercased; alphanumerics and underscores are
		// preserved; runs of other characters collapse to a single
		// dash; leading and trailing dashes are stripped.
		// Usage: [{{ .title }}](#{{ .title | anchor }})
		"anchor": anchorSlug,

		// code wraps s in a fenced markdown code block with the given
		// language identifier.
		// Usage: {{ code "bash" .example }}
		"code": func(lang, s string) string { return "```" + lang + "\n" + s + "\n```" },

		// --- data helpers ---

		// default returns the value if non-empty, otherwise the fallback.
		// Usage: {{ .version | default "dev" }}
		"default": func(fallback string, val any) any {
			if val == nil {
				return fallback
			}
			if s, ok := val.(string); ok && s == "" {
				return fallback
			}
			return val
		},

		// env reads an environment variable.
		// Usage: {{ env "HOME" }}
		"env": os.Getenv,

		// --- file and path helpers ---

		// include reads a file, renders it as a text/template with the
		// same function map and data, and returns the result as
		// template.HTML. The template.HTML return type tells the HTML
		// engine to treat the content as safe and not re-escape it;
		// in text/template mode it prints as a plain string.
		//
		// SECURITY: the caller is responsible for trusting the content
		// of the included file. Template values substituted inside an
		// included file are NOT contextually HTML-escaped even when
		// the top-level template uses the HTML engine.
		//
		// Usage: {{ include "src/header.bash" }}
		"include": func(path string) (htmltemplate.HTML, error) {
			raw, err := os.ReadFile(path)
			if err != nil {
				return "", fmt.Errorf("include %q: %w", path, err)
			}
			tmpl, err := template.New(filepath.Base(path)).
				Funcs(template.FuncMap(funcs)).
				Option("missingkey=zero").
				Parse(string(raw))
			if err != nil {
				return "", fmt.Errorf("include %q: %w", path, err)
			}
			var buf bytes.Buffer
			if err := tmpl.Execute(&buf, data); err != nil {
				return "", fmt.Errorf("include %q: %w", path, err)
			}
			return htmltemplate.HTML(buf.String()), nil
		},

		// glob returns a sorted list of file paths matching a pattern.
		// Uses filepath.Glob syntax. Returns an empty slice (not error)
		// when nothing matches.
		// Usage: {{ range glob "src/*/*.bash" }}{{ include . }}{{ end }}
		"glob": func(pattern string) ([]string, error) {
			matches, err := filepath.Glob(pattern)
			if err != nil {
				return nil, fmt.Errorf("glob %q: %w", pattern, err)
			}
			sort.Strings(matches)
			return matches, nil
		},

		// dirs returns the sorted unique parent directories of files
		// matching a glob pattern. Only directories that contain at
		// least one matching file are returned.
		// Usage: {{ range dirs "src/*/*.bash" }}...{{ end }}
		"dirs": func(pattern string) ([]string, error) {
			matches, err := filepath.Glob(pattern)
			if err != nil {
				return nil, fmt.Errorf("dirs %q: %w", pattern, err)
			}
			seen := make(map[string]bool)
			var result []string
			for _, m := range matches {
				dir := filepath.Dir(m)
				if !seen[dir] {
					seen[dir] = true
					result = append(result, dir)
				}
			}
			sort.Strings(result)
			return result, nil
		},

		// basename returns the last element of a path.
		// Usage: {{ basename "src/arrays" }} → "arrays"
		"basename": filepath.Base,

		// exists reports whether a file exists.
		// Usage: {{ if exists "src/arrays/push.man" }}...{{ end }}
		"exists": func(path string) bool {
			_, err := os.Stat(path)
			return err == nil
		},

		// --- shdoc helpers ---

		// shdoc parses structured comments from a bash file and returns
		// a []FuncDoc slice so templates can render documentation in
		// any format (markdown, HTML, plain text, etc.).
		// Usage: {{ range shdoc "src/arrays/push.bash" }}{{ .Name }}{{ end }}
		"shdoc": parseShdoc,

		// shdocTroff parses structured comments from a bash file and
		// returns troff-formatted man page content. Convenience wrapper
		// around shdoc for the man page template.
		// Usage: {{ shdocTroff "src/arrays/push.bash" }}
		"shdocTroff": shdocTroff,
	}
	return funcs
}

// indentLines prepends n spaces to every non-empty line of s.
// Empty lines are preserved as-is to avoid introducing trailing
// whitespace.
func indentLines(n int, s string) string {
	pad := strings.Repeat(" ", n)
	lines := strings.Split(s, "\n")
	for i, line := range lines {
		if line != "" {
			lines[i] = pad + line
		}
	}
	return strings.Join(lines, "\n")
}

// anchorSlug converts a heading to a GitHub-flavored markdown anchor
// slug: lowercased; a-z, 0-9, and underscore preserved; runs of other
// characters collapse to a single dash; leading and trailing dashes
// stripped. Example: "Hello, World!" → "hello-world".
func anchorSlug(s string) string {
	var b strings.Builder
	b.Grow(len(s))
	lastDash := true // suppresses leading dash
	for _, r := range strings.ToLower(s) {
		switch {
		case r >= 'a' && r <= 'z', r >= '0' && r <= '9', r == '_':
			b.WriteRune(r)
			lastDash = false
		default:
			if !lastDash {
				b.WriteByte('-')
				lastDash = true
			}
		}
	}
	return strings.TrimSuffix(b.String(), "-")
}

// ---------------------------------------------------------------------
// shdoc: extract structured comments from bash files
//
// Parses comment blocks with @description, @arg, @stdout, @stderr,
// @exitcode, and @example tags above function definitions into
// structured FuncDoc values. Templates consume these directly to
// render documentation in any format (troff, markdown, HTML, ...).
// shdocTroff is a convenience wrapper that emits troff for the man
// page template.
// ---------------------------------------------------------------------

// FuncDoc holds the parsed documentation for a single shell function.
// Fields are exported so they can be accessed from templates, e.g.
// {{ range shdoc "src/arrays/push.bash" }}{{ .Name }}{{ end }}.
type FuncDoc struct {
	Name        string     // function name (e.g. "shlib::version")
	Description string     // @description text
	Args        []ArgDoc   // parsed @arg lines
	Stdout      string     // @stdout text
	Stderr      string     // @stderr text
	ExitCodes   []ExitCode // parsed @exitcode lines
	Examples    []string   // @example lines (raw code lines)
}

// ArgDoc is one parsed @arg line: "$1 string The command name".
// Type and Description may be empty when the source line has fewer
// than three whitespace-separated fields.
type ArgDoc struct {
	Position    string // e.g. "$1", "$@"
	Type        string // e.g. "string", "int"
	Description string // human-readable description
}

// ExitCode is one parsed @exitcode line: "0 Always succeeds".
// Description may be empty when the source line has only a code.
type ExitCode struct {
	Code        string // e.g. "0", "127"
	Description string // human-readable description
}

// parseArgLine splits "$1 string The command name" into an ArgDoc.
// Missing fields are left empty.
func parseArgLine(s string) ArgDoc {
	parts := strings.SplitN(s, " ", 3)
	a := ArgDoc{Position: parts[0]}
	if len(parts) >= 2 {
		a.Type = parts[1]
	}
	if len(parts) >= 3 {
		a.Description = parts[2]
	}
	return a
}

// parseExitCodeLine splits "0 Always succeeds" into an ExitCode.
// Description may be empty.
func parseExitCodeLine(s string) ExitCode {
	parts := strings.SplitN(s, " ", 2)
	e := ExitCode{Code: parts[0]}
	if len(parts) >= 2 {
		e.Description = parts[1]
	}
	return e
}

// parseShdoc reads a bash file and extracts FuncDoc entries from
// structured comment blocks immediately preceding function definitions.
// Functions without a @description tag are silently skipped — this is
// deliberate, so that undocumented helpers don't appear in generated docs.
func parseShdoc(path string) ([]FuncDoc, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, fmt.Errorf("shdoc %q: %w", path, err)
	}
	defer f.Close()

	var docs []FuncDoc
	var current FuncDoc
	inComment := false
	inExample := false

	scanner := bufio.NewScanner(f)
	for scanner.Scan() {
		line := scanner.Text()
		trimmed := strings.TrimSpace(line)

		// Check for function definition — captures the preceding comment block.
		// Matches patterns like: shlib::name() { or function shlib::name() {
		if (strings.Contains(trimmed, "()") || strings.HasPrefix(trimmed, "function ")) && current.Description != "" {
			// Extract function name.
			name := trimmed
			name = strings.TrimPrefix(name, "function ")
			if idx := strings.Index(name, "("); idx >= 0 {
				name = name[:idx]
			}
			name = strings.TrimSpace(name)
			current.Name = name
			docs = append(docs, current)
			current = FuncDoc{}
			inComment = false
			inExample = false
			continue
		}

		// Parse comment lines.
		if strings.HasPrefix(trimmed, "#") {
			// Strip the leading "#" and any single following space.
			content := strings.TrimPrefix(trimmed, "#")
			content = strings.TrimPrefix(content, " ")

			switch {
			case strings.HasPrefix(content, "@description "):
				inComment = true
				inExample = false
				current.Description = strings.TrimPrefix(content, "@description ")

			case strings.HasPrefix(content, "@arg "):
				inExample = false
				current.Args = append(current.Args, parseArgLine(strings.TrimPrefix(content, "@arg ")))

			case strings.HasPrefix(content, "@stdout "):
				inExample = false
				current.Stdout = strings.TrimPrefix(content, "@stdout ")

			case strings.HasPrefix(content, "@stderr "):
				inExample = false
				current.Stderr = strings.TrimPrefix(content, "@stderr ")

			case strings.HasPrefix(content, "@exitcode "):
				inExample = false
				current.ExitCodes = append(current.ExitCodes, parseExitCodeLine(strings.TrimPrefix(content, "@exitcode ")))

			case strings.HasPrefix(content, "@example"):
				inExample = true

			case inExample:
				// Example lines are indented code following @example.
				current.Examples = append(current.Examples, strings.TrimPrefix(content, "  "))

			default:
				// Non-tag comment lines — ignore (or could append to description).
			}
			continue
		}

		// Non-comment, non-function line — reset if we were tracking.
		if inComment && trimmed != "" {
			current = FuncDoc{}
			inComment = false
			inExample = false
		}
	}

	if err := scanner.Err(); err != nil {
		return nil, fmt.Errorf("shdoc %q: %w", path, err)
	}

	return docs, nil
}

// shdocTroff parses a bash file and returns troff-formatted man page
// content for all documented functions found in it. It is a thin
// wrapper around parseShdoc that consumes the structured FuncDoc data.
func shdocTroff(path string) (string, error) {
	docs, err := parseShdoc(path)
	if err != nil {
		return "", err
	}

	var buf bytes.Buffer
	for _, d := range docs {
		// Function name as subsection header.
		fmt.Fprintf(&buf, ".SS %s\n", d.Name)

		// Calling convention: bold name, italic arguments.
		// e.g. .BI "shlib::cmd_exists " "command"
		// In troff .BI, alternating quoted strings flip bold/italic:
		// the name is bold, the first arg italic; a literal " " between
		// args keeps the next arg italic instead of bold.
		if len(d.Args) > 0 {
			fmt.Fprintf(&buf, ".BI %q", d.Name+" ")
			for i, a := range d.Args {
				// Prefer the type as the displayed placeholder,
				// falling back to the positional ($1, $@) if absent.
				name := a.Position
				if a.Type != "" {
					name = a.Type
				}
				if i > 0 {
					buf.WriteString(" \" \"")
				}
				fmt.Fprintf(&buf, " %q", name)
			}
			buf.WriteString("\n")
		}

		// Description.
		fmt.Fprintf(&buf, ".PP\n%s\n", d.Description)

		// Arguments — detailed tagged list.
		if len(d.Args) > 0 {
			buf.WriteString(".PP\n\\fBArguments:\\fR\n")
			for _, a := range d.Args {
				if a.Type != "" || a.Description != "" {
					fmt.Fprintf(&buf, ".TP\n\\fI%s\\fR (%s)\n%s\n", a.Position, a.Type, a.Description)
				} else {
					fmt.Fprintf(&buf, ".TP\n%s\n", a.Position)
				}
			}
		}

		// Stdout.
		if d.Stdout != "" {
			fmt.Fprintf(&buf, ".PP\n\\fBStdout:\\fR %s\n", d.Stdout)
		}

		// Stderr.
		if d.Stderr != "" {
			fmt.Fprintf(&buf, ".PP\n\\fBStderr:\\fR %s\n", d.Stderr)
		}

		// Exit codes — tagged list.
		if len(d.ExitCodes) > 0 {
			buf.WriteString(".PP\n\\fBExit codes:\\fR\n")
			for _, ec := range d.ExitCodes {
				if ec.Description != "" {
					fmt.Fprintf(&buf, ".TP\n\\fB%s\\fR\n%s\n", ec.Code, ec.Description)
				} else {
					fmt.Fprintf(&buf, ".TP\n%s\n", ec.Code)
				}
			}
		}

		// Examples — indented no-fill block.
		if len(d.Examples) > 0 {
			buf.WriteString(".PP\n\\fBExample:\\fR\n.RS\n.nf\n")
			for _, ex := range d.Examples {
				fmt.Fprintf(&buf, "%s\n", ex)
			}
			buf.WriteString(".fi\n.RE\n")
		}
	}

	return buf.String(), nil
}

// ---------------------------------------------------------------------
// Core functions
// ---------------------------------------------------------------------

// parseKVPairs parses a slice of "key=value" strings into a map.
// Values are split on the first "=" only, so "a=b=c" yields key "a"
// with value "b=c". Returns an error if any argument has no "=".
func parseKVPairs(args []string) (map[string]any, error) {
	m := make(map[string]any, len(args))
	for _, arg := range args {
		idx := strings.Index(arg, "=")
		if idx < 1 {
			return nil, fmt.Errorf("invalid argument (expected key=value): %q", arg)
		}
		key := arg[:idx]
		val := arg[idx+1:]
		m[key] = val
	}
	return m, nil
}

// loadValues builds the template data map by loading an optional JSON
// file and merging in key=value overrides. Key=value pairs take
// precedence over JSON keys.
func loadValues(jsonPath string, kvPairs []string) (map[string]any, error) {
	data := make(map[string]any)

	// Load JSON values file if provided.
	if jsonPath != "" {
		raw, err := os.ReadFile(jsonPath)
		if err != nil {
			return nil, fmt.Errorf("reading values file %q: %w", jsonPath, err)
		}
		if err := json.Unmarshal(raw, &data); err != nil {
			return nil, fmt.Errorf("invalid JSON in %q: %w", jsonPath, err)
		}
	}

	// Apply key=value overrides.
	kv, err := parseKVPairs(kvPairs)
	if err != nil {
		return nil, err
	}
	for k, v := range kv {
		data[k] = v
	}

	return data, nil
}

// devVersion is the fallback template version when no version is
// provided by git tags, the JSON values file, or key=value overrides.
const devVersion = "0.0.0-dev"

// gitValues detects template values from the git repository at dir.
// The version comes from an exact-match tag on HEAD (a leading "v" is
// stripped, so tag "v0.6.5" yields "0.6.5"); the date comes from the
// HEAD commit's committer date in YYYY-MM-DD form. Exact match only:
// commits between releases get no version from git, never a stale one.
// The date is commit-content-addressed, so rendering the same commit
// is deterministic. Returns an error when dir is not inside a git work
// tree (or git is unavailable); callers should treat that as "no git".
func gitValues(dir string) (map[string]any, error) {
	git := func(args ...string) *exec.Cmd {
		cmd := exec.Command("git", args...)
		cmd.Dir = dir
		return cmd
	}
	if err := git("rev-parse", "--is-inside-work-tree").Run(); err != nil {
		return nil, fmt.Errorf("not inside a git work tree: %w", err)
	}

	data := make(map[string]any)

	// Date from the HEAD commit's committer date (short ISO form).
	if out, err := git("log", "-1", "--format=%cs", "HEAD").Output(); err == nil {
		if d := strings.TrimSpace(string(out)); d != "" {
			data["date"] = d
		}
	}

	// Version from an exact-match tag on HEAD, if one exists.
	if out, err := git("describe", "--tags", "--exact-match", "HEAD").Output(); err == nil {
		if tag := strings.TrimSpace(string(out)); tag != "" {
			data["version"] = strings.TrimPrefix(tag, "v")
		}
	}

	return data, nil
}

// resolveValues builds the template data map with layered sources,
// lowest priority first:
//
//  1. JSON values file (may be empty).
//  2. Git detection at dir (exact-match tag on HEAD -> version,
//     HEAD commit date -> date); skipped when not in a git work tree.
//  3. key=value overrides (highest priority, as in loadValues).
//
// If no source provides a version, the dev default devVersion is set.
// If no source provides a date, the current date (YYYY-MM-DD) is used —
// only reachable outside a git work tree, where no commit date exists.
func resolveValues(jsonPath string, kvPairs []string, dir string) (map[string]any, error) {
	data, err := loadValues(jsonPath, nil)
	if err != nil {
		return nil, err
	}

	// Git layer overrides JSON values.
	if gitData, err := gitValues(dir); err == nil {
		for k, v := range gitData {
			data[k] = v
		}
	}

	// key=value overrides win over everything.
	kv, err := parseKVPairs(kvPairs)
	if err != nil {
		return nil, err
	}
	for k, v := range kv {
		data[k] = v
	}

	if s, _ := data["version"].(string); s == "" {
		data["version"] = devVersion
	}
	if s, _ := data["date"].(string); s == "" {
		data["date"] = time.Now().Format("2006-01-02")
	}

	return data, nil
}

// useHTMLEngine reports whether the template at path should be rendered
// using html/template based on its filename. Templates whose effective
// extension (after stripping .gotmpl / .tmpl) is .html or .htm use the
// HTML engine for contextual auto-escaping. All other templates use
// text/template unchanged.
func useHTMLEngine(path string) bool {
	base := filepath.Base(path)
	base = strings.TrimSuffix(base, ".gotmpl")
	base = strings.TrimSuffix(base, ".tmpl")
	return strings.HasSuffix(base, ".html") || strings.HasSuffix(base, ".htm")
}

// renderTemplate parses and executes the template at tmplPath with the
// given data. The template engine is selected by useHTMLEngine based on
// the filename: *.html.gotmpl (or *.htm.gotmpl) uses html/template for
// contextual auto-escaping; everything else uses text/template.
// Rendering happens into a buffer so that no partial output is produced
// on error.
func renderTemplate(tmplPath string, data map[string]any) ([]byte, error) {
	raw, err := os.ReadFile(tmplPath)
	if err != nil {
		return nil, fmt.Errorf("reading template %q: %w", tmplPath, err)
	}

	// Use the file's base name as the template name for clearer errors.
	name := filepath.Base(tmplPath)
	funcs := templateFuncs(data)

	var buf bytes.Buffer
	if useHTMLEngine(tmplPath) {
		tmpl, err := htmltemplate.New(name).
			Funcs(htmltemplate.FuncMap(funcs)).
			Option("missingkey=zero").
			Parse(string(raw))
		if err != nil {
			return nil, fmt.Errorf("parsing template %q: %w", tmplPath, err)
		}
		if err := tmpl.Execute(&buf, data); err != nil {
			return nil, fmt.Errorf("rendering template %q: %w", tmplPath, err)
		}
	} else {
		tmpl, err := template.New(name).
			Funcs(template.FuncMap(funcs)).
			Option("missingkey=zero").
			Parse(string(raw))
		if err != nil {
			return nil, fmt.Errorf("parsing template %q: %w", tmplPath, err)
		}
		if err := tmpl.Execute(&buf, data); err != nil {
			return nil, fmt.Errorf("rendering template %q: %w", tmplPath, err)
		}
	}

	return buf.Bytes(), nil
}

// writeOutput writes content to the given path, or to stdout if path
// is "-".
func writeOutput(path string, content []byte) error {
	if path == "-" {
		_, err := os.Stdout.Write(content)
		return err
	}
	return os.WriteFile(path, content, 0644)
}

// ---------------------------------------------------------------------
// CLI entry points
// ---------------------------------------------------------------------

// usage prints the help message to stderr.
func usage(color bool) {
	title := colorize(colorBold, "render", color)
	cyan := func(s string) string { return colorize(colorCyan, s, color) }
	bold := func(s string) string { return colorize(colorBold, s, color) }

	fmt.Fprintf(os.Stderr, `%s - Render Go templates with optional input values

%s
  go run ./hack/render.go -t <template> -o <output> [options] [key=value ...]

%s
  %s  Path to Go template file (.gotmpl)
  %s  Output file path, or "-" for stdout

%s
  %s  Path to JSON values file
  %s      Disable colorized output
  %s      Show this help message

%s
  Values from key=value arguments override values loaded from the JSON
  file. Key=value arguments are always treated as strings. JSON values
  can be any type (strings, numbers, booleans, arrays, objects).

  Additionally, inside a git repository the version is auto-detected
  from an exact-match tag on HEAD (leading "v" stripped) and the date
  from the HEAD commit date. key=value overrides win over both; without
  any version source the default is 0.0.0-dev, and without any date
  source the current date is used.

  Template files named *.html.gotmpl (or *.htm.gotmpl) are rendered
  with html/template for contextual auto-escaping. All other files
  use text/template.

%s
  go run ./hack/render.go -t tmpl/readme.gotmpl -o README.md
  go run ./hack/render.go -t tmpl/readme.gotmpl -o - name=shlib version=1.0
  go run ./hack/render.go -t tmpl/page.html.gotmpl -o out.html -f values.json

%s
  strings:  upper, lower, title, trim, join, split,
            hasPrefix, hasSuffix, trimPrefix, trimSuffix,
            replace, repeat, indent, nindent
  markdown: anchor, code
  data:     default, env
  files:    include, glob, dirs, basename, exists
  shdoc:    shdoc, shdocTroff
`,
		title,
		bold("Usage:"),
		bold("Required:"),
		cyan("-t, -template"), cyan("-o, -output   "),
		bold("Options:"),
		cyan("-f, -values   "), cyan("-no-color"), cyan("-h, -help"),
		bold("Notes:"),
		bold("Examples:"),
		bold("Template functions:"),
	)
}

// parseArgs parses command-line flags and positional arguments.
func parseArgs() *config {
	cfg := &config{}

	// Register flags with short and long forms.
	flag.StringVar(&cfg.templatePath, "template", "", "")
	flag.StringVar(&cfg.templatePath, "t", "", "")
	flag.StringVar(&cfg.outputPath, "output", "", "")
	flag.StringVar(&cfg.outputPath, "o", "", "")
	flag.StringVar(&cfg.valuesPath, "values", "", "")
	flag.StringVar(&cfg.valuesPath, "f", "", "")
	flag.BoolVar(&cfg.noColor, "no-color", false, "")

	// Override the default usage to show our custom help.
	flag.Usage = func() {
		usage(useColor(cfg.noColor))
	}

	flag.Parse()

	// Remaining positional args are key=value pairs.
	cfg.kvPairs = flag.Args()

	return cfg
}

// run is the main logic, separated from main() so it can return an
// error instead of calling os.Exit directly. This makes it testable.
func run() error {
	cfg := parseArgs()
	color := useColor(cfg.noColor)

	// Show help if requested (flag package handles -h automatically,
	// but we also handle the case where no args are given).
	if cfg.templatePath == "" || cfg.outputPath == "" {
		if cfg.templatePath == "" && cfg.outputPath == "" && len(cfg.kvPairs) == 0 && cfg.valuesPath == "" {
			// No args at all — show help.
			usage(color)
			return nil
		}
		if cfg.templatePath == "" {
			return fmt.Errorf("-t/--template is required")
		}
		return fmt.Errorf("-o/--output is required")
	}

	// Step 1: Load values from JSON file, git detection (tag on HEAD ->
	// version, commit date -> date), and key=value args, in that order
	// of increasing priority. Falls back to the dev version default.
	data, err := resolveValues(cfg.valuesPath, cfg.kvPairs, ".")
	if err != nil {
		return err
	}

	if cfg.valuesPath != "" {
		printInfo(fmt.Sprintf("Loaded values from %s", cfg.valuesPath), color)
	}
	if len(cfg.kvPairs) > 0 {
		printInfo(fmt.Sprintf("Applied %d key=value override(s)", len(cfg.kvPairs)), color)
	}

	// Step 2: Parse and render the template.
	content, err := renderTemplate(cfg.templatePath, data)
	if err != nil {
		return err
	}

	printInfo(fmt.Sprintf("Rendered template %s", cfg.templatePath), color)

	// Step 3: Write the output.
	if err := writeOutput(cfg.outputPath, content); err != nil {
		return fmt.Errorf("writing output to %q: %w", cfg.outputPath, err)
	}

	if cfg.outputPath != "-" {
		printInfo(fmt.Sprintf("Wrote output to %s", cfg.outputPath), color)
	}

	return nil
}

func main() {
	if err := run(); err != nil {
		color := useColor(false)
		printError(err.Error(), color)
		os.Exit(1)
	}
}
