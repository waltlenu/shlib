# shlib

[![CI](https://github.com/waltlenu/shlib/actions/workflows/ci.yml/badge.svg)](https://github.com/waltlenu/shlib/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/waltlenu/shlib.svg)](LICENSE)
[![Bash](https://img.shields.io/badge/bash-4.4%2B-4EAA25?logo=gnubash)](https://www.gnu.org/software/bash/)

A library of reusable [Bash](https://en.wikipedia.org/wiki/Bash_(Unix_shell)) shell functions.

- Just [one file](https://github.com/waltlenu/shlib/blob/dist/shlib.bash), but a long one 😜
  - easy to download and source
  - but assembled from [fragments](src), so it's manageable
- Pure Bash:
  - Idiomatic
  - No external binaries[^1]
  - Bash `>= 4.4`
- Won't pollute the environment
  - Every function is "name-spaced" by prefixing it with `shlib::`
  - Every global variable is "name-spaced" by prefixing it with `SHLIB_`
- Strict mode (`set -euo pipefail`) enabled
- Fully tested with [bats](https://github.com/bats-core/bats-core)
- Statically analysed with [ShellCheck](https://github.com/koalaman/shellcheck)
- Yes, I let AI assistants help me but I watch their work with suspicion 👹

[^1]: Whenever possible

## Functions

93 functions, organized by prefix:

| Prefix | Count | Description |
|---|---|---|
| `shlib::arr_` | 11 | Array operations |
| `shlib::cmd_` | 4 | Command helpers (exists, retry, timeout, locking) |
| `shlib::kv_` | 16 | Key-value maps |
| `shlib::msg_` | 24 | Message and status output |
| `shlib::str_` | 14 | String utilities |
| `shlib::time_` | 10 | Time and durations |
| `shlib::ui_` | 11 | Terminal UI: ANSI colors, headers, spinner |
| `shlib::version`, `shlib::list_*` | 3 | Version and introspection |

Full reference in the [man page](https://github.com/waltlenu/shlib/blob/dist/shlib.7).

## Usage

_**Don't** just "curl pipe bash it"_

⚠️ First, **please read** the [code](https://github.com/waltlenu/shlib/blob/dist/shlib.bash), at least the top of the file.

That's where all the global instructions/variables are located. The rest of the file is made up Bash function definitions. Everything _should_ be inoffensive because I don't want errors in my own scripts, but **don't** take my word for it.

I recommend downloading the latest version of this library and sourcing it in your Bash script:

```bash
#!/usr/bin/env bash

curl -fsSL --remote-name \
  "https://raw.githubusercontent.com/waltlenu/shlib/dist/shlib.bash"

# Load library
source shlib.bash

# Use library functions
shlib::msg_einfon "Hello 🌍"
```

**macOS:** the system Bash is 3.2, which is too old. Install a current
Bash via Homebrew (`brew install bash`) and use that shell to source
shlib.

But if you prefer the very [latest](https://raw.githubusercontent.com/waltlenu/shlib/dist/shlib.bash), or just copy a function, go ahead.

### Copying functions

Most functions are self-contained. The exceptions: the `shlib::ui_ansi_*`
table functions read the `SHLIB_ANSI_*` global arrays defined at the top
of `shlib.bash`, and `shlib::time_elapsed` calls `shlib::time_duration`.
Copy those together with their dependencies.

### Examples

Each function's `@example` doc comments are rendered in the man page and
HTML docs. The `shlib::ui_ansi_` functions print pretty colors 😀

![shlib demo](examples/demo.gif)

The demo script lives in [`examples/`](examples/) — run it with `mise run examples`, or re-record the video with `mise run vhs`.

### Documentation

Read the [HTML docs](https://waltlenu.github.io/shlib) or the [man page](https://github.com/waltlenu/shlib/blob/dist/shlib.7) locally:

```bash
man ./shlib.7
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for architecture, development setup, and conventions.

### TODO

Plenty of features still missing:

- [ ] ui: add a confirmation prompt
- [ ] sys: add functions like is_root
- [ ] make tmp file, dir
- [ ] random string functions

## License

MIT License - see [LICENSE](LICENSE) for details.
