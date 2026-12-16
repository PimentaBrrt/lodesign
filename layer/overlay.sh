#!/usr/bin/env bash
# Copy LoDesign's own files over a DesignCraft checkout (the app icon) and note the fork in NOTICE.
#
#   layer/overlay.sh <designcraft checkout>
set -euo pipefail
LAYER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$1"

cp -R "$LAYER/overlay/." .

if ! head -1 NOTICE | grep -qx 'LoDesign'; then
  {
    printf 'LoDesign\n'
    printf 'LoDesign is a modified fork of DesignCraft (https://github.com/storytold/designcraft):\n'
    printf "the product name, app icon, Help links and update check were changed. DesignCraft's notice follows.\n\n"
    cat NOTICE
  } > NOTICE.lodesign
  mv NOTICE.lodesign NOTICE
fi
