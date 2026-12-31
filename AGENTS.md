# AGENTS.md

## ⚠️ Public Repository — Read Before Pushing

This is a **public** GitHub repository (`waltlenu/shlib`). 
Everything pushed here is visible to the world.

- **Double-check** `git status` and `git diff` before every `git push`
- Never commit secrets, API keys, tokens, or personal information
- Review `.gitignore` to ensure sensitive files aren't tracked
- Be mindful of commit history — once pushed, it's public permanently
- When in doubt, ask before pushing

## Project Overview

`shlib` is a Bash function library assembled from modular source fragments
in `src/` using a Go template renderer (`hack/render.go`).

- Edit source fragments in `src/`, never generated output files
- Run `make build` to regenerate output files
- Run `make all` to verify (lint + format + test)

See `CLAUDE.md` for detailed architecture and conventions.
