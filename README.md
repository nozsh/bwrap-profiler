A minimalist pure Bash CLI [bubblewrap](https://github.com/containers/bubblewrap) wrapper with a LEGO-style profile system.

![](assets/image.jpg)

Only dependency is `bwrap` itself (package `bubblewrap` on most distros).

---

> [!WARNING]
> `.profile` and `.core` files can contain arbitrary bash code, and that code runs directly on the host with your real user privileges, before bwrap sandbox even starts.
>
> Treat these files exactly like any other shell scripts, never load their from untrusted source without reading it first.

## Usage

```bash
run-sandbox [-r <cmd>] [-p [profile]] [-c [core]]... [-d <dir>] [-a <path>[;path...]]... [-A <path>[;path...]]...

Run command (-r) required unless profile or core sets it via '@run'.

Options:
-r, --run <cmd>        Run command. Overrides '@run' from files.
-p, --profile [name]   Load NAME.profile. No value: list profiles.
-c, --core [name]      Load NAME.core directly. Repeatable, ';'-separated
                       (-c "gpu;network"). No value: list cores.
-d, --dir <path>       Dir for auto-bind(rw)+chdir. Overrides '@dir'.
-a, --allow-dir <path> Extra bind, read-write. Repeatable, ';'-separated.
-A, --allow-ro <path>  Extra bind, read-only. Repeatable, ';'-separated.
--dry-run              Print assembled bwrap command, do not run it.
-v, --version          Print version / Check updates and exit.
-h, --help             Show this help.
```

**Examples:**

```bash
run-sandbox -p -c                              # list profiles and cores
run-sandbox -c "gpu;x11" -r "glxinfo -B"       # load cores in cli, no profile
run-sandbox -p starsector                      # profile
run-sandbox -p starsector -c network           # profile + extra core
run-sandbox -c base -r "/tmp/x/bin" --dry-run  # check command, do not run it
```

## Installation

This is just Bash script:

- use it on place
- add to `.bashrc`/`.zshrc`/etc file
- copy or create symlink into `~/.local/bin/`

Whichever you prefer. And dont forget to create config dir.

## Config dir

Exactly two locations are checked, `run-sandbox.d` next to the script itself, then `~/.config/run-sandbox.d`.

There is no override flag and no environment variable for this, _keep it simple._

## File types

- `*.profile`: selected via `-p` option and intended to serve as self-contained configurations.
- `*.core`: reusable building blocks that can be pulled in via `@include` or loaded via `-c` option.

This CLI core loading is useful for testing a single core in isolation, profile building, or for layering extra functionality of an existing profile.

## Core security baseline (hardcoded)

- `--unshare-all`
- `--cap-drop ALL`
- `--die-with-parent`
- `--new-session`
- `--proc /proc`
- `--dev /dev`
- `--tmpfs /tmp`

Everything else comes from profile/core files.

## Plain lines

Anything not matching a directive (`@`) is parsed as bwrap argument: variables, `$(command)` substitution, all work as in normal bash.

```bash
--bind "/path with space" "/path with space"
--ro-bind /usr /usr
```

_Blank lines ignored._

## Directives

Lines starting with `@` are directives, not raw bwrap arguments:

| Directive                  | Meaning                                                                                                    |
| -------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `@include NAME`            | load `NAME.core`                                                                                           |
| `@dir PATH`                | sandbox dir (auto-bind rw + chdir), unless overridden by `-d`. Available as `$SANDBOX_DIR` in later lines. |
| `@allow PATH[;PATH...]`    | extra bind, read-write. Same as `-a`.                                                                      |
| `@allow-ro PATH[;PATH...]` | extra bind, read-only. Same as `-A`.                                                                       |
| `@run CMD`                 | run command, unless overridden by `-r`                                                                     |

CLI flag always wins over matching directive in the same file.

Core is only run once per invocation, if multiple files `@include` the same core, later includes are just skipped.

If core ends up including itself, directly or through another core, that is throw error and script aborts.

## Code blocks

Triple backtick on its own line, like a markdown fenced code block:

````bash
```
GPU_MOUNTS=()
for dev in /dev/nvidia* /dev/dri*; do
  [ -e "$dev" ] && GPU_MOUNTS+=("--dev-bind" "$dev" "$dev")
done
```
````

Code blocks executes in current shell via `eval`. Variables and arrays stay visible in every later line, in the same file and any file processed afterward (same process, no isolation between files).

Use `--dry-run` to check assembled command matches what you expect if something seems missing.

<!--## Auto-bind (TODO)-->

<!--## Included cores (TODO)-->

## Dry run

`--dry-run` prints fully assembled `bwrap` command instead of executing it.

Use it to check exactly what will be happen if you not sure or for debug.

## Updates

Running `-v`/`--version` checks for a newer release too.

## License

[MIT](LICENSE).
