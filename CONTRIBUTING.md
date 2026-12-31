# Contributing to shlib

Thanks for contributing! This document covers the architecture and conventions
for adding functions to the library.

## Architecture

Source fragments in `src/` are assembled into output files via Go templates and the `hack/render.go` CLI tool. **Never edit the generated output files directly** — edit the source fragments in `src/`, then run `mise run build`.

Generated output files (gitignored; published via the `dist` branch and GitHub releases):

| Output file | Source extension | Template | Description |
|---|---|---|---|
| `shlib.bash` | `.bash` | `tmpl/shlib.bash.gotmpl` | The library |
| `shlib.example.bash` | `.sh` | `tmpl/shlib.example.bash.gotmpl` | Usage examples |
| `shlib.7` | `.bash` comments | `tmpl/shlib.7.gotmpl` | Man page (auto-generated from `@description` comment blocks via `shdoc`) |

Bats tests are also generated: per-module files in `tests/` (from `tmpl/module.bats.gotmpl` and `src/header.bats`), which are gitignored. `mise test` runs them in parallel.

## Project Structure

```
src/
├── header.bash / .bats / .sh / .man   <- Preambles for each output type
├── footer.bash / .sh / .man           <- Footers for each output type
├── _core/                              <- Core functions (sorts first)
│   ├── version.bash                    <- Implementation (one file per function)
│   ├── version.bats                    <- Tests
│   └── version.sh                      <- Example usage
├── arrays/                             <- Section directories (auto-discovered)
│   ├── push.bash
│   ├── push.bats
│   └── push.sh
├── cmd/
├── kv/
├── msg/
├── strings/
├── time/
├── ui/
tmpl/                                   <- Go template files
hack/render.go                          <- Template renderer CLI (stdlib only)
tests/                                  <- Generated per-module Bats tests, gitignored (mise test)
```

Sections are auto-discovered by globbing `src/*/*.EXT` — adding a new directory with the right file extensions is enough. `_core/` sorts first due to the underscore prefix; all other sections sort alphabetically.

## Adding a New Function

1. Create the source files in `src/<section>/`:
   - `src/<section>/<function>.bash` — Implementation (with `@description` comment block)
   - `src/<section>/<function>.bats` — Tests
   - `src/<section>/<function>.sh` — Example usage
   - No `.man` file needed — the man page is auto-generated from the `@description`/`@arg`/`@exitcode`/`@example` comment block in the `.bash` file
2. Run `mise run build` to regenerate all output files
3. Run `mise run all` to verify (lint + format + test)

To add a new section, create a new directory under `src/` — no template changes needed.

## Development Setup

This project uses [mise](https://mise.jdx.dev/) for tool version management and task running:

```bash
mise install    # Install all tools (go, shellcheck, shfmt, bats)
```

## Commands

All build tasks are defined in `mise.toml` — list them with `mise tasks`:

```bash
# Build (compile Go renderer + assemble output files from src/ fragments)
mise run build

# Run all checks (build + lint + format + test + docs)
mise run all

# Lint the library
mise run lint

# Check / auto-fix formatting
mise run format
mise run fmt

# Run tests (per-module, in parallel)
mise run test

# Render the HTML documentation site (index.html)
mise run docs

# Run the example script
mise run example

# View man page
mise run man

# Show shlib version
mise run version

# Remove generated files
mise run clean
```

## Rules

- **Always edit `src/` fragments, never the generated output files**
- **Always run `mise run build` after changing source fragments**
- When adding or modifying a function, update all three file types (.bash, .bats, .sh)
- The man page is auto-generated from the structured comment block in the `.bash` file — keep comments accurate
- Always format code with shfmt
- The `src/header.man` and `src/footer.man` are hand-written troff for the top/bottom of the man page

## Testing

Tests use [Bats](https://github.com/bats-core/bats-core). Test fragments go in `src/<section>/<function>.bats` and are assembled into per-module files in `tests/` (gitignored) — `mise test` runs them in parallel.
