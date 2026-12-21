#!/bin/bash

set -euo pipefail

kitty_bundle_id=net.kovidgoyal.kitty
extensions=(txt md markdown rst log json yaml yml toml ini conf cfg)

if ! duti_bin="$(command -v duti)"; then
  if command -v brew >/dev/null; then
    brew_bin="$(command -v brew)"
  elif [ -x /opt/homebrew/bin/brew ]; then
    brew_bin=/opt/homebrew/bin/brew
  else
    brew_bin=/usr/local/bin/brew
  fi

  "$brew_bin" install duti
  duti_bin="$("$brew_bin" --prefix)/bin/duti"
fi

status=0
for extension in "${extensions[@]}"; do
  if ! declarations="$("$duti_bin" -e "$extension")"; then
    printf 'Fresh Finder setup: could not resolve .%s to a macOS file type.\n' "$extension" >&2
    continue
  fi

  file_type="$(awk '$1 == "identifier:" { print $2; exit }' <<< "$declarations")"
  case "$file_type" in
    ''|dyn.*|public.item|public.content|public.data|public.text)
      printf 'Fresh Finder setup: no specific macOS file type for .%s.\n' "$extension" >&2
      continue
      ;;
  esac

  if ! "$duti_bin" -s "$kitty_bundle_id" "$file_type" all; then
    printf 'Fresh Finder setup: could not set Kitty as the default for .%s (%s).\n' "$extension" "$file_type" >&2
    status=1
  fi
done

exit "$status"
