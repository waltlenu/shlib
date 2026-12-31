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
