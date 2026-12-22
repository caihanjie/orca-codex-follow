# orca-codex-follow

Make a plain terminal `codex` follow Orca's currently selected Codex account.

Orca stores each managed Codex account in an isolated home:

- Linux: `~/.orca/codex-accounts/<account-id>/home` (or `$ORCA_USER_DATA_PATH/codex-accounts/...`, or `~/.config/orca/...`)
- macOS: `~/Library/Application Support/orca/codex-accounts/<account-id>/home`

When you run `codex` outside Orca, Codex normally uses `~/.codex` (the "system" account), which is independent of Orca's selection. This wrapper reads Orca's active Codex account and sets `CODEX_HOME` accordingly before launching the real `codex`.

## Behavior

1. If `CODEX_HOME` is already set (for example inside an Orca pane), the wrapper passes through unchanged.
2. If Orca is running and has a managed Codex account selected, `CODEX_HOME` is set to that account's managed home.
3. If Orca explicitly selects `system`, the wrapper uses normal `~/.codex`. If the selection or managed home cannot be read, the launch fails with an error.
4. `ORCA_CODEX_FOLLOW=0` disables the wrapper for one command.
5. `ORCA_CODEX_ACCOUNT=<id|system>` forces a specific account regardless of Orca's selection.
6. `ORCA_CODEX_FOLLOW_DIRS` (or `./install.sh --dirs <colon-separated paths>`) restricts following to launches started under those directories; anywhere else behaves like normal `codex`.

## Install

Linux / macOS:

```bash
git clone https://github.com/caihanjie/orca-codex-follow.git
cd orca-codex-follow
./install.sh
```

Then open a new terminal and verify:

```bash
which codex
codex --version
```

The wrapper is installed to `~/.local/orca-codex-follow/bin/codex`, and that directory is prepended to `PATH` in your shell rc file. The real codex path is saved to `~/.local/orca-codex-follow/real-codex`.

Restrict following to certain working directories (e.g. only hosts where you want this behavior):

```bash
./install.sh --dirs "/mnt/data/hj:$HOME/.orca"
```

This writes `ORCA_CODEX_FOLLOW_DIRS` into `~/.local/orca-codex-follow/config`. Matching is by resolved current working directory prefix.

## Usage

Switch the account in Orca's status bar, or:

```bash
orca account select --agent codex --account you@example.com
orca account select --agent codex --account system
```

New terminal `codex` launches then follow the active account automatically.

## Notes

- Does not copy or share `auth.json` between machines. Each login remains independent.
- Orca panes keep their own per-pane account because they already set `CODEX_HOME`.
- Requires the Orca CLI to be reachable at `~/.orca/cli/bin/orca`, `/Applications/Orca.app/...`, or `orca` in `PATH`; override with `ORCA_CLI_BIN`.

## PATH-independent entry on Mac

The Mac installation also points `~/.local/bin/codex` to the wrapper.
Orca terminals that were opened before the PATH block was added can then
resolve the wrapper through `~/.local/bin`. This covers `codex resume`
as well as a fresh session. An explicit `CODEX_HOME` still takes
precedence, including one assigned by Orca.

The wrapper's `real-codex` file points to
`~/.local/bin/codex-ds-current`, which links to the custom binary. Upgrades
replace that link. For rollback or before uninstalling, restore
`~/.local/bin/codex` to the desired real binary using the host's
`CHANGELOG_system.md`.

## Uninstall

```bash
./uninstall.sh
```
