# ScriptGuard

A lightweight encapsulation and audit layer for shell scripts on Linux using `systemd` and SHA-256 hash tracking.

## What it does
1. **Watches** a directory (default `~/scripts`) for newly created or modified `.sh` / shebang scripts and registers their SHA-256 hash as `UNTESTED`.
2. **Wraps** execution via `sguard`. If a script's hash isn't marked `SANDBOX_VERIFIED`, it logs the run to `untested_runs.log` (and optionally blocks execution when `SGUARD_STRICT=1`).
3. **Provides terminal commands** to flip verification status (`sguard-flip`) and inspect all available lists (`sguard-list`).

## Requirements
- `bash`
- `coreutils` (`sha256sum`, `realpath`)
- `inotify-tools` (for `scriptguard-watch.sh`)
- `systemd` (user instance)

## Install
```bash
chmod +x install.sh
./install.sh
systemctl --user daemon-reload
systemctl --user enable --now scriptguard-watch.service
```

Make sure `~/.local/bin` is on your `PATH`.

## Usage

### Run a script through the wrapper
```bash
sguard ~/scripts/example.sh
# Block untested scripts instead of just logging:
SGUARD_STRICT=1 sguard ~/scripts/example.sh
```

### Flip a script's hash status
```bash
# Toggle between UNTESTED and SANDBOX_VERIFIED
sguard-flip ~/scripts/example.sh

# Set explicitly
sguard-flip ~/scripts/example.sh SANDBOX_VERIFIED
sguard-flip ~/scripts/example.sh UNTESTED
```

### Inspect lists in the terminal
```bash
sguard-list            # Summary of available lists and counts
sguard-list untested   # List UNTESTED script hashes and paths
sguard-list verified   # List SANDBOX_VERIFIED script hashes and paths
sguard-list runs       # View log of untested executions
sguard-list registry   # View full TSV registry
```

## State files
Stored in `${XDG_DATA_HOME:-$HOME/.local/share}/scriptguard/`:
- `registry.tsv` — `<sha256>	<status>	<path>	<timestamp>`
- `untested_runs.log` — Append-only audit log of untested script executions
