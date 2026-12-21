# dotfiles

Managed with [chezmoi](https://chezmoi.io). Currently: Claude Code user config (`~/.claude`).

```sh
brew install chezmoi pre-commit gitleaks
chezmoi init --apply EduardBargues/dotfiles
cd "$(chezmoi source-path)" && pre-commit install
```

After Claude Code changes a managed file (e.g. `/config` writes `settings.json`): `chezmoi diff`, then `chezmoi re-add`.

Requires `jq` (statusline) and `python3` (context-guard hook). The hook's baseline is machine-local and not tracked.
