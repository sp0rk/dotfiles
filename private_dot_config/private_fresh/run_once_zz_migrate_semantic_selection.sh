#!/bin/bash

set -euo pipefail

# Sort after plugins so the package exists before removing the old copy.
test -f plugins/packages/semantic-selection/semantic-selection.ts

unmodified_or_missing() {
  local path="$1" original_blob="$2"
  if [ ! -e "$path" ] && [ ! -L "$path" ]; then
    return 0
  fi
  [ -f "$path" ] && [ ! -L "$path" ] &&
    [ "$(git hash-object --no-filters -- "$path")" = "$original_blob" ]
}

legacy_entry=plugins/semantic_selection.ts
legacy_helper=plugins/lib/semantic-selection.ts
if unmodified_or_missing "$legacy_entry" 1e0a9f7a02a972c3e4231ddd69f885514d6803c7 &&
  unmodified_or_missing "$legacy_helper" 128d9e2d36f1f1459d0298627ae4b6da91b55ed1; then
  rm -f -- "$legacy_entry" "$legacy_helper"
else
  printf 'Kept the locally modified Fresh semantic selection plugin in %s/plugins\n' "$PWD" >&2
fi
