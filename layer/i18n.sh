#!/usr/bin/env bash
# Fetch the translations a LoDesign tree embeds, renamed to match it. DesignCraft's catalogs live in
# storytold/craft-i18n (at the commit in the tree's craft-i18n.rev), and crates/ui-egui/build.rs
# embeds them from CRAFT_I18N_DIR. rename.sh turned "DesignCraft" into "LoDesign" in the English
# keys (`tr("About LoDesign")`), so the catalogs get the same rename, or those strings show in
# English. Then the rows the layer adds.
#
#   layer/i18n.sh <dir> <lodesign tree>
#
# <dir> is replaced. Point CRAFT_I18N_DIR at it (an absolute Windows path on Windows).
set -euo pipefail
DIR="$1"
REV="$(tr -d '[:space:]' < "$2/craft-i18n.rev")"

rm -rf "$DIR"
git init -q "$DIR"
git -C "$DIR" config core.autocrlf false
git -C "$DIR" fetch -q --depth=1 https://github.com/storytold/craft-i18n.git "$REV"
git -C "$DIR" checkout -q FETCH_HEAD
cd "$DIR/locales"

# Only the catalogs LoDesign reads: each locale's designcraft.tsv and the shared common.tsv.
ls */designcraft.tsv */common.tsv 2>/dev/null | xargs -r grep -l "DesignCraft" | xargs -r sed -i 's/DesignCraft/LoDesign/g'

# The texts lodesign.patch adds: Help › Check for Updates through MCP (updates_ui.rs), which
# DesignCraft's updater answers, and the links to DesignCraft's site that open nothing (app.rs).
PTBR=pt-br/designcraft.tsv
[ -f "$PTBR" ] || PTBR=pt-br/common.tsv
[ -z "$(tail -c1 "$PTBR")" ] || echo >> "$PTBR"
row() {
  grep -qF $'\t'"$1"$'\t' "$PTBR" || printf '\t%s\t%s\n' "$1" "$2" >> "$PTBR"
}
row "LoDesign updates itself: every day it looks for a new version and installs it." \
    "O LoDesign se atualiza sozinho: todo dia ele procura uma versão nova e instala."
row "LoDesign has no help page for this." \
    "O LoDesign não tem página de ajuda para isso."
echo "craft-i18n $REV in $DIR"
