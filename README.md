# dotfiles

Managed with [chezmoi](https://chezmoi.io). macOS (Apple Silicon) only.

| Source | What it manages |
|---|---|
| `dot_zshrc` | `~/.zshrc` (Homebrew PATH, zoxide, autosuggestions, syntax highlighting, Pure prompt) |
| `dot_claude/` | Claude Code user config (`~/.claude`) |
| `run_onchange_before_install-packages.sh` | Homebrew, CLI formulae and GUI apps (casks) |

Agents: see `CLAUDE.md`.

New Mac (installs Homebrew, packages and apps, then the dotfiles):

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply EduardBargues/dotfiles
cd "$(chezmoi source-path)" && pre-commit install
```

## Day to day

- Edit a dotfile: edit it in `$(chezmoi source-path)`, then `chezmoi diff` and `chezmoi apply`.
- Add/remove a package: edit the `FORMULAE`/`CASKS` arrays in `run_onchange_before_install-packages.sh`, then `chezmoi apply` (the script reruns when it changes; it never uninstalls).

Manual steps after setup: sign in to the apps, `gh auth login`, `git config --global user.name/user.email`, grant Rectangle and Handy their macOS permissions.

After Claude Code changes a managed file (e.g. `/config` writes `settings.json`): `chezmoi diff`, then `chezmoi re-add`.

Requires `jq` (statusline) and `python3` (context-guard hook). The hook's baseline is machine-local and not tracked.
