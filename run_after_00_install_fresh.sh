#!/bin/bash

set -euo pipefail

fresh_bin="$HOME/.local/bin/fresh"

case "$(uname -s)" in
  Linux)
    if [ ! -x "$fresh_bin" ]; then
      installer="$(mktemp)"
      trap 'rm -f -- "$installer"' EXIT
      curl -fsSL https://raw.githubusercontent.com/sinelaw/fresh/v0.5.13/scripts/install.sh -o "$installer"
      FRESH_BIN_DIR="$HOME/.local/bin" FRESH_INSTALL_DIR="$HOME/.local/share/fresh-editor" \
        sh "$installer" --no-desktop-integration
    fi
    ;;
  Darwin)
    if command -v brew >/dev/null; then
      brew_bin="$(command -v brew)"
    elif [ -x /opt/homebrew/bin/brew ]; then
      brew_bin=/opt/homebrew/bin/brew
    else
      brew_bin=/usr/local/bin/brew
    fi

    if ! "$brew_bin" list --versions fresh-editor >/dev/null; then
      "$brew_bin" install fresh-editor
    fi

    mkdir -p "$HOME/.local/bin"
    ln -sfn "$("$brew_bin" --prefix fresh-editor)/bin/fresh" "$fresh_bin"
    ;;
  *)
    exit 0
    ;;
esac

test -x "$fresh_bin"
printf -v git_editor '%q' "$fresh_bin"
git config --global core.editor "$git_editor --simple"
