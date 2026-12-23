# dotfiles (chezmoi source)

This repo is the chezmoi source directory (`chezmoi source-path`, usually `~/.local/share/chezmoi`). Files here are templates for files in `$HOME`. Edit here, not the `$HOME` copies (or `chezmoi re-add` after a live edit).

## Layout

| Source | Target / role |
|---|---|
| `dot_zshrc` | `~/.zshrc` |
| `dot_claude/` | `~/.claude/` (global Claude Code config: `CLAUDE.md`, `settings.json`, statusline, hooks) |
| `run_onchange_before_install-packages.sh` | Not a file in `$HOME`: a script chezmoi runs before applying files, again each time its content changes. Installs Homebrew, formulae (`FORMULAE`) and casks (`CASKS`). |
| `dot_config/git/config` | `~/.config/git/config`: `init.templateDir = ~/.git-template`. Git also reads `~/.gitconfig` (unmanaged: credential helpers, identity), which wins on conflicts. |
| `run_onchange_after_install-git-template.sh` | Not a file in `$HOME`: builds `~/.git-template` with `pre-commit init-templatedir`, so every clone and `git init` installs the pre-commit hook, and installs it in the source directory. The hook is generated, never tracked (it embeds the machine's pre-commit path). |
| `README.md`, `CLAUDE.md` | Repo docs only; listed in `.chezmoiignore` so they are not copied to `$HOME`. |
| `.pre-commit-config.yaml` | gitleaks secret scan. Dot-prefixed source files are ignored by chezmoi. |

chezmoi naming: `dot_` → leading `.`, `executable_` → `chmod +x`, `run_onchange_before_` → script run before files when its hash changes. Any new repo-only file must be added to `.chezmoiignore`.

## Workflows

- Change a managed file: edit the source here, then `chezmoi diff` and `chezmoi apply`.
- A tool changed the live file (e.g. Claude Code `/config` writes `~/.claude/settings.json`): `chezmoi diff`, then `chezmoi re-add <path>`.
- Start managing a new file: `chezmoi add <path>`.
- Add/remove a package: edit the arrays in `run_onchange_before_install-packages.sh`, then `chezmoi apply` (it reruns the script). Keep it idempotent (skip already-installed items); it never uninstalls.
- Verify before committing: `chezmoi diff` shows nothing unexpected; `bash -n` on edited scripts.

## Rules

- Never commit secrets, tokens, or machine-local state (e.g. the context-guard hook baseline). The gitleaks pre-commit hook must pass; don't bypass it.
- `chezmoi apply` on a script change installs software on the user's machine; confirm with the user before running it.
- macOS only (Apple Silicon, Homebrew at `/opt/homebrew`).
