# AGENTS.md

## ⚠️ Public Repository — Read Before Pushing

This is a **public** GitHub repository (`waltlenu/shlib`).
Everything pushed here is visible to the world.

- **Double-check** `git status` and `git diff` before every `git push`
- Never commit secrets, API keys, tokens, or personal information
- Review `.gitignore` to ensure sensitive files aren't tracked
- Be mindful of commit history — once pushed, it's public permanently
- When in doubt, ask before pushing

---

# shlib — Agent Rules

`shlib` is a Bash function library assembled from `src/` fragments via a Go template renderer (`hack/render.go`).
See [CONTRIBUTING.md](CONTRIBUTING.md) for architecture and contributor documentation.

## Golden rules

- **Never edit generated output files** (`shlib.bash`, `shlib.example.bash`, `shlib.7`, `index.html`, `tests/`).
  Edit fragments in `src/`, then run `mise run build`.
- **Always verify with `mise run all`** (build + lint + format + test) when done.
- All functions use the `shlib::` namespace prefix; global variables use `SHLIB_`.
- When adding or modifying a function, update all three fragment types: `.bash` (implementation), `.bats` (tests), `.sh` (example).
- **Keep hand-written man page fragments in sync** (`src/footer.man`, `src/dependencies.man`) when functions or variables are added, removed, or renamed; see "Man page fragments" below.
- **Keep `README.md` in sync for the same changes** — it is hand-written and must not reference functions, prefixes, or counts that no longer exist (e.g. the Functions table and usage examples).

## Code style

- Use `#!/usr/bin/env bash` shebang; strict mode is enabled: `set -euo pipefail`
- Use pure bash whenever possible; must support bash version 3
- Quote all variables: `"${var}"`
- Use `[[` for conditionals, not `[`
- Use lowercase with underscores for local variables
- Use UPPERCASE for readonly/exported variables

## Comment format (drives man page generation)

```bash
# @description Brief one-line summary
# @arg $1 string Parameter description
# @arg $2 int Another parameter
# @stdout Description of output
# @exitcode 0 Success
# @exitcode 1 Error condition
# @example
#   my_function "example" 42
```

## Man page fragments (keep in sync)

`src/header.man`, `src/footer.man`, and `src/dependencies.man` are
hand-written; only per-function docs are generated from `.bash`
comments. When you add, remove, or rename a function or variable, also
update these fragments:

- `src/footer.man` EXAMPLES: reference only functions that exist, with
  current names and newline semantics.
- `src/footer.man` ENVIRONMENT: list every `SHLIB_*` variable defined in
  `src/header.bash`.
- `src/dependencies.man`: keep in sync with "Runtime external commands"
  below.

After API changes, check for staleness:

```bash
# Functions named in footer.man must exist
grep -o 'shlib::[a-z_0-9]*' src/footer.man | sort -u | while read -r fn; do
    grep -rq "${fn}()" src --include="*.bash" || echo "stale: $fn"
done

# Variables in header.bash must be documented in footer.man
grep -o 'SHLIB_[A-Z_]*' src/header.bash | sort -u | while read -r v; do
    grep -q "$v" src/footer.man || echo "undocumented: $v"
done

# Rebuild and review the rendered man page
mise run build
mise run man
```

## Runtime external commands

A few shlib functions shell out to standard POSIX utilities. Keep this
list and the man page section in `src/dependencies.man` in sync whenever
you add or remove an external command:

- `date` — `msg_*` timestamps, `time_now`/`time_nowiso`/`time_today`/`time_elapsed`/`time_fromunix`, `cmd_locked`
- `sed` — `msg_*` and `time_nowiso` timezone formatting
- `tr` — `str_toupper`, `str_tolower`
- `sort` — `arr_sort`, `list_functions`, `list_variables`
- `sleep` — `cmd_retry`, `cmd_timeout`, `cmd_locked`, `ui_spinner`
- `mkdir`, `rm`, `cat` — `cmd_locked` lock directory
- `dirname` — `SHLIB_DIR` in `header.bash`

All are POSIX-standard and present by default on Linux/macOS; no
third-party tools are required. `cmd_retry`, `cmd_timeout`, `cmd_locked`,
`ui_spinner`, and `kv_map` also execute commands supplied by the caller
(by design, not dependencies). Build/test tools (go, bats, shellcheck,
shfmt via mise) are build-time only and not listed here.
