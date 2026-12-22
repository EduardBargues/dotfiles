#!/bin/bash
# Installs Homebrew and the packages below. chezmoi re-runs this whenever
# this file changes, so add or remove a package here and run `chezmoi apply`.
# Safe to re-run: already-installed items are skipped.

set -u

log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m[warn] %s\033[0m\n' "$*"; }

[ "$(uname -s)" = "Darwin" ] || exit 0

FORMULAE=(
  aria2
  chezmoi
  gh
  git
  gitleaks
  node
  pre-commit
  pure
  pyenv
  uv
  zoxide
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# --adopt takes over an app already in /Applications (e.g. a manually installed Chrome).
CASKS=(
  claude-code
  discord
  google-chrome
  handy
  rectangle
  slack
  visual-studio-code
  whatsapp
)

# Homebrew (its installer also installs the Xcode Command Line Tools)
if [ ! -x /opt/homebrew/bin/brew ] && ! command -v brew >/dev/null 2>&1; then
  log "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
command -v brew >/dev/null 2>&1 || { warn "Homebrew not found. Stopping."; exit 1; }

log "Updating Homebrew"
brew update

log "Installing formulae"
for f in "${FORMULAE[@]}"; do
  if brew list --formula "$f" >/dev/null 2>&1; then
    echo "  already installed: $f"
  else
    brew install "$f" || warn "failed to install formula: $f"
  fi
done

log "Installing apps (casks)"
for c in "${CASKS[@]}"; do
  if brew list --cask "$c" >/dev/null 2>&1; then
    echo "  already installed: $c"
  else
    brew install --cask --adopt "$c" || warn "failed to install cask: $c"
  fi
done
