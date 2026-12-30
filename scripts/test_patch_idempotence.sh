#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Fail fast before the long build: patch series must be idempotent and JS must parse.
set -eu
PORT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TREE=${1:?Usage: test_patch_idempotence.sh /path/to/openwrt-checkout}
TREE=$(realpath "$TREE")

sh "$PORT/port/scripts/apply-openwrt-patches.sh" "$TREE"
sh "$PORT/port/scripts/apply-luci-patches.sh" "$TREE"

for change in "$PORT"/port/luci-patches/*.patch; do
	grep '^+++ b/' "$change" | sed 's#^+++ b/##' | while IFS= read -r file; do
		case "$file" in
		*.js) node --check "$TREE/feeds/luci/$file" ;;
		esac
	done
done
echo 'Patch idempotence and LuCI JS syntax OK'
