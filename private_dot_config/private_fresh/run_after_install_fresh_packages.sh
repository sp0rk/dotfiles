#!/bin/bash

set -e

packages_dir="$PWD/plugins/packages"
upstream_url=https://github.com/sinelaw/fresh-plugins
text_actions_url=https://github.com/PavelLoparev/fresh-text-actions-plugin

needs_package() {
  [ ! -e "$packages_dir/$1" ] && [ ! -L "$packages_dir/$1" ]
}

missing=()
for package in color-highlighter decode-lens spellcheck; do
  if needs_package "$package"; then
    missing+=("$package")
  fi
done

if [ "${#missing[@]}" -eq 0 ] && ! needs_package fresh-text-actions-plugin; then
  exit 0
fi

mkdir -p "$packages_dir"
scratch=$(mktemp -d "$packages_dir/.install.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT

install_package() {
  local source="$1" url="$2"
  test -s "$source/package.json"
  # Record the upstream URL so Fresh can update the installed copy.
  printf '{ "installed_from": "%s" }\n' "$url" > "$source/.fresh-source.json"
  mv -n -- "$source" "$packages_dir/"
}

if [ "${#missing[@]}" -gt 0 ]; then
  git clone --depth 1 "$upstream_url" "$scratch/upstream"
  for package in "${missing[@]}"; do
    install_package "$scratch/upstream/$package" "$upstream_url#$package"
  done
fi

if needs_package fresh-text-actions-plugin; then
  git clone --depth 1 "$text_actions_url" "$scratch/fresh-text-actions-plugin"
  install_package "$scratch/fresh-text-actions-plugin" "$text_actions_url"
fi
