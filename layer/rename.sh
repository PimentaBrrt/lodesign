#!/usr/bin/env bash
# Rename DesignCraft to LoDesign in a DesignCraft checkout: every case-sensitive "DesignCraft" in
# the Rust sources and the translation catalogs, so the English keys (`tr("…")`, the i18n tables)
# stay in step. Lowercase `designcraft` (crate names, the exe, env vars, the file extension, the app
# id) and the `DesignApp` type are kept.
#
#   layer/rename.sh <designcraft checkout>
#
# Put back after the rename, because there the name is not text on screen:
#   craft_file_formats::Format::DesignCraft(Json)   enum variants of craft-libs, outside the tree
#   assets/fonts/hidden-chars/DesignCraftHidden*.ttf   files of the tree, included by path
#   "Brochure.DesignCraft" (engine tests)              the file extension in another case
#   "Hello DesignCraft" (render tests)                 the test counts its 15+ glyphs
# The PDF export's internal marker (`DesignCraftHiddenOCG`, crates/pdf) and the portable data
# folder (`DesignCraftData`) are renamed with all the code that reads them, so each stays in step.
set -euo pipefail
cd "$1"

grep -rlI "DesignCraft" crates apps --include='*.rs' --include='*.tsv' \
  | xargs -r sed -i \
      -e 's/DesignCraft/LoDesign/g' \
      -e 's/craft_file_formats::Format::LoDesign/craft_file_formats::Format::DesignCraft/g' \
      -e 's#hidden-chars/LoDesignHidden#hidden-chars/DesignCraftHidden#g' \
      -e 's/Brochure\.LoDesign/Brochure.DesignCraft/g'
sed -i 's/"Hello LoDesign"/"Hello DesignCraft"/' crates/render/src/tests.rs
