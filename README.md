# dotfiles

My Mac setup: shell config, Claude Code config, and the list of apps and command-line tools I use. One command turns a brand-new Mac into my machine.

macOS on Apple Silicon only.

## What are dotfiles, and what is chezmoi?

"Dotfiles" are the config files in your home folder whose names start with a dot, such as `~/.zshrc` (shell settings) or `~/.claude/` (Claude Code settings). Keeping them in a Git repo gives you a backup, a history of changes, and an easy way to copy your setup to another computer.

[chezmoi](https://chezmoi.io) (pronounced "shay-mwa") is the tool that copies files between this repo and your home folder. You need to know three things about it:

1. **It keeps its own copy of the repo.** chezmoi clones this repo to `~/.local/share/chezmoi`, called the *source directory*. Run `chezmoi cd` to open a shell there.
2. **File names describe the target.** Git can't easily store hidden files or file permissions, so chezmoi encodes them in the name:

   | Name in this repo | Becomes in your home folder |
   |---|---|
   | `dot_zshrc` | `~/.zshrc` (`dot_` means a leading `.`) |
   | `dot_claude/` | `~/.claude/` |
   | `executable_statusline.sh` | `statusline.sh`, made executable |
   | `run_onchange_before_install-packages.sh` | Nothing. It's a script chezmoi *runs* (see below) |

3. **Changes flow in one direction unless you say otherwise.** You edit the copy in the repo, and `chezmoi apply` writes it into your home folder. If something edits the live file instead (for example Claude Code saving its settings), `chezmoi re-add` copies that change back into the repo.

## What's in here

| In the repo | What it does |
|---|---|
| `dot_zshrc` | Terminal setup: puts Homebrew on the PATH and loads zoxide (smarter `cd`), command autosuggestions, syntax highlighting, and the Pure prompt. |
| `dot_claude/` | Claude Code user config: global instructions (`CLAUDE.md`), `settings.json`, a status line script, and a hook that warns when something new starts loading into every session. |
| `run_onchange_before_install-packages.sh` | Installs Homebrew, then the command-line tools (`FORMULAE` list) and apps (`CASKS` list). chezmoi runs it on the first setup and again whenever the file changes. Already-installed items are skipped. |
| `dot_config/git/config` | Points Git's `init.templateDir` at `~/.git-template`, so every `git clone` and `git init` installs a pre-commit hook. A repo without a `.pre-commit-config.yaml` commits as before. |
| `run_onchange_after_install-git-template.sh` | Builds `~/.git-template` with `pre-commit init-templatedir` after the packages are installed, and turns on the commit checks in this repo. |
| `README.md`, `CLAUDE.md` | Docs for humans and for AI agents. Listed in `.chezmoiignore`, so they are not copied to your home folder. |
| `.pre-commit-config.yaml` | Runs [gitleaks](https://github.com/gitleaks/gitleaks) before each commit to block passwords or tokens from being committed. |

## Set up a new Mac

Open Terminal and run:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply EduardBargues/dotfiles
```

This downloads chezmoi, clones this repo, installs Homebrew and every package and app, and writes the config files. It asks for your Mac password when Homebrew installs. It is safe to run again if it stops halfway.

Things a script can't do for you:

- Sign in to Chrome, VS Code, Slack, Discord, WhatsApp, and Claude.
- Run `gh auth login` to connect the GitHub CLI.
- Set your Git identity: `git config --global user.name "…"` and `git config --global user.email "…"`.
- Grant Rectangle and Handy the macOS permissions they ask for (Accessibility, Microphone).

## Everyday use

**Change a config file**

```sh
chezmoi edit ~/.zshrc   # opens the repo copy in your editor
chezmoi diff            # preview what would change in your home folder
chezmoi apply           # write the changes
```

**An app changed a config file itself** (for example Claude Code's `/config` writes `~/.claude/settings.json`)

```sh
chezmoi diff                              # see how the live file differs from the repo
chezmoi re-add ~/.claude/settings.json    # copy the live version into the repo
```

**Start tracking another file**

```sh
chezmoi add ~/.gitconfig
```

**Add or remove an app or tool**: edit the `FORMULAE` or `CASKS` list in `run_onchange_before_install-packages.sh`, then run `chezmoi apply`. Removing a name from the list does not uninstall it. Run `brew uninstall <name>` for that.

**Save changes to GitHub**: the repo is a normal Git repo.

```sh
chezmoi cd                # go to the source directory
git add -A && git commit -m "…" && git push
exit                      # back to where you were
```

**Get changes made on another Mac**

```sh
chezmoi update   # git pull + chezmoi apply
```

## Requirements and notes

- The Claude Code status line needs `jq`, and the hook needs `python3`. Both ship with recent macOS versions.
- The hook's baseline file (`~/.claude/hooks/context-guard.baseline.json`) belongs to each machine and is not tracked.
- Clones made before the Git template existed have no pre-commit hook. Run `git init` inside one to add it; it overwrites nothing.
- Never commit secrets. If gitleaks blocks a commit, remove the secret; don't skip the check.
