#!/usr/bin/env bash
# Fail when a tree made by build-tree.sh could check DesignCraft's releases. LoDesign updates
# through install/atualizar.ps1: such a check would offer to replace LoDesign with DesignCraft.
#
#   layer/update-guard.sh <dir>
#
# DesignCraft's app always holds an updater (updates_ui.rs's Runtime), and a copy "managed" by
# another program never ticks it: no check at start, no check from Help, no offer. The layer marks
# every copy managed by LoDesign's installer in apps/designcraft/src/main.rs. This script checks
# that this holds, and looks for the calls that start a check (craft-update's check_at_start,
# check_now and check_for_update) anywhere else in the app's code. Tests are left out (test
# modules, tests.rs files, tests/ folders and #[cfg(test)] items), as their updaters never reach
# the network.
set -euo pipefail
cd "$1"

fail() { echo "::error::$1"; exit 1; }
UI=crates/ui-egui/src/updates_ui.rs
MAIN=apps/designcraft/src/main.rs

# The desktop app marks itself managed by the installer, and nothing turns that or the check at
# start back on.
grep -qE '^ *app\.set_updates_managed\(Some\(designcraft_ui_egui::updates_ui::INSTALLER\)\);$' "$MAIN" \
  || fail "$MAIN no longer marks the app managed by LoDesign's installer"
on=$(grep -rnE 'set_startup_update_check\(true\)|set_updates_managed\(None\)' apps crates --include='*.rs' \
  | grep -vE '(^|/)tests(/|\.rs:)|_tests\.rs:' | grep -v "^$UI:" || true)
[ -z "$on" ] || { echo "$on"; fail "something turns the update check back on; see above"; }
# A managed copy never ticks its updater.
grep -qE '^ *if rt\.managed\.is_some\(\) \{$' "$UI" || fail "$UI no longer skips the updater of a managed copy"

# craft-update's Updater is built only in updates_ui.rs's Runtime (never ticked, as above).
# Only files that use craft_update count: other crates have their own `Updater` types.
built=$(for f in $(grep -rlE 'craft_update' apps crates --include='*.rs' | xargs -r grep -lE 'Updater::new\(' | grep -vE '(^|/)tests(/|\.rs$)|_tests\.rs$'); do
  awk -v file="$f" '/^(pub(\([a-z]+\))? )?mod tests/ { exit } /Updater::new\(/ { code = $0; sub(/^[ \t]+/, "", code); print file ":" code }' "$f"
done | grep -vxF "$UI:updater: Updater::new(&crate::UPDATE_APP, env!(\"CARGO_PKG_VERSION\"))," || true)
[ -z "$built" ] || { echo "$built"; fail "DesignCraft builds an updater outside updates_ui.rs's Runtime; see above"; }

# file:code pairs (the code trimmed): the calls in updates_ui.rs's tick, which a managed copy never
# reaches.
ALLOWED=(
  "$UI:rt.updater.check_now();"
  "$UI:rt.updater.check_at_start();"
)
found=$(grep -rlE '\.check_at_start\(|\.check_now\(|check_for_update\(' apps crates --include='*.rs' \
  | grep -vE '(^|/)tests(/|\.rs$)|_tests\.rs$' || true)
calls=$(for f in $found; do
  awk -v file="$f" '
    /^(pub(\([a-z]+\))? )?mod tests/ { exit }
    /#\[cfg\((all\()?test/ { attr = FNR }
    /\.check_at_start\(|\.check_now\(|check_for_update\(/ && !(attr && FNR - attr <= 3) {
      code = $0; sub(/^[ \t]+/, "", code); print file ":" code
    }' "$f"
done)

bad=0
while IFS= read -r call; do
  [ -n "$call" ] || continue
  ok=0
  for a in "${ALLOWED[@]}"; do [ "$call" = "$a" ] && ok=1; done
  if [ "$ok" = 0 ]; then echo "$call"; bad=1; fi
done <<< "$calls"
[ "$bad" = 0 ] || fail "DesignCraft checks for updates outside the layer's stub; see the calls above"
echo "No update check outside the layer's stub."
