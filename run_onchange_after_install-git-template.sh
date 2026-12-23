#!/bin/bash
# Builds ~/.git-template so every git clone and git init installs the
# pre-commit hook (dot_config/git/config points init.templateDir at it).
# The hook is generated, not tracked: it embeds this machine's pre-commit path.
# Also installs the hook in this source directory, cloned before the template existed.

set -eu

[ "$(uname -s)" = "Darwin" ] || exit 0
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
command -v pre-commit >/dev/null 2>&1 || { echo "[warn] pre-commit not found; skipping git template"; exit 0; }

pre-commit init-templatedir "$HOME/.git-template" >/dev/null
git -C "${CHEZMOI_SOURCE_DIR:-$(chezmoi source-path)}" init -q
