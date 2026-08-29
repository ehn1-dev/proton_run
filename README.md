# proton-run

Launch Windows programs with any installed Proton version, straight from the
command line:

```console
$ proton 'Battle.net Launcher.exe'
```

`proton` finds every Proton that Steam installed **and** every custom build
(Proton-GE, TKG, …) dropped into a `compatibilitytools.d` directory, lets you
pick one, sets the environment Proton expects, and — when the build needs it —
runs everything inside the matching Steam Linux Runtime container.

It is a single Bash script with no dependencies beyond `bash`, `awk`, `sed`,
`grep`, and a working Proton install.

## Install

```console
$ git clone <this repo> proton-run
$ cd proton-run
$ ./install.sh          # symlinks bin/proton into ~/.local/bin + bash completion
```

Or just put `bin/proton` anywhere on your `PATH`.

## Usage

```
proton <program.exe> [args...]              run a program (shorthand for 'run')
proton run [options] <program.exe> [args]   run a program
proton list                                 list installed Proton versions
proton info                                 show detected paths and config
proton kill [options]                       kill wine processes in a prefix
proton help                                 show this help
```

### Run options

| Option | Meaning |
| --- | --- |
| `-v, --version <name>` | Proton to use: exact name, partial match, or `#N` from `proton list`. Default: newest installed, or `$PROTON_RUN_DEFAULT_VERSION`. |
| `-p, --prefix <dir>` | Compat-data / prefix directory. Default: `$PROTON_RUN_PREFIX`, else `~/.local/share/proton/prefixes/default`. |
| `-e, --env KEY=VAL` | Extra environment variable (repeatable). |
| `--runtime <mode>` | `auto` (default) uses the Steam Linux Runtime container when the Proton build requires it; `none` skips it. |
| `-n, --dry-run` | Print the exact command instead of running it. |

### Environment

| Variable | Meaning |
| --- | --- |
| `PROTON_RUN_DEFAULT_VERSION` | Default version selector (name / partial / `#N`). |
| `PROTON_RUN_PREFIX` | Default prefix directory. |
| `PROTON_RUN_EXTRA_DIRS` | Extra `:`-separated directories to scan for Proton builds. |
| `NO_COLOR` | Disable colored output. |

## Examples

```console
# what's installed?
$ proton list
  #  NAME                       SOURCE  VERSION
  1  GE-Proton9-20              custom  GE-Proton9-20
* 2  Proton - Experimental      steam   9.0-20250401
  3  Proton 9.0 (Beta)          steam   9.0-4
  4  Proton 8.0                 steam   8.0-5
* = default — override with -v <name> or $PROTON_RUN_DEFAULT_VERSION

# run the Battle.net launcher with the newest Proton, in the default prefix
$ proton 'Battle.net Launcher.exe'

# run an installer with Proton-GE, matched by partial name
$ proton -v GE-Proton run setup.exe

# give World of Warcraft its own prefix and pin Proton 8.0
$ proton -v 8.0 -p ~/prefixes/wow 'Battle.net.exe'

# pick by list index, pass an env var through to the game
$ proton -v '#1' -e DXVK_HUD=fps game.exe

# see what would run without running it
$ proton --dry-run game.exe

# something hung — kill the prefix
$ proton kill -p ~/prefixes/wow
```

## How it works

For `proton run foo.exe` the script sets:

- `STEAM_COMPAT_DATA_PATH` – the prefix directory (created on first use; Proton
  makes the Wine prefix under `pfx/`)
- `STEAM_COMPAT_CLIENT_INSTALL_PATH` – your Steam install

then execs the Proton build's own `proton run foo.exe`. If the build's
`toolmanifest.vdf` declares `require_tool_appid` for `SteamLinuxRuntime_soldier`
/ `_sniper`, and that runtime is installed, the call is wrapped with the
runtime's `_v2-entry-point --verb=run --`.

### Where it looks for Proton

- `~/.steam/steam`, `~/.steam/root`, `~/.local/share/Steam`, the Flatpak data
  dir (`~/.var/app/com.valvesoftware.Steam/...`) and the Snap data dir
  (`~/snap/steam/common/...`) — each `steamapps/common` and
  `compatibilitytools.d`
- extra library folders listed in `libraryfolders.vdf`
- anything in `$PROTON_RUN_EXTRA_DIRS`

A directory counts as a Proton build if it contains an executable `proton`
script.

## Caveats

- Battle.net and other multi-process launchers keep helper processes alive after
  the main window closes; use `proton kill` to clean up a prefix.
- Running Proton outside the Steam client is well-trodden but not officially
  supported. If an app misbehaves, try a different Proton (`-v`), a fresh prefix
  (`-p`), or `--runtime none`.
- Anti-cheat that depends on the Steam client will not work this way.
- With a **Snap** Steam install, Proton runs fine but everything happens outside
  Snap's confinement. Keep prefixes somewhere always readable (the default
  `~/.local/share/proton/prefixes` is fine) and expect the occasional missing
  library that the Snap would otherwise provide.
