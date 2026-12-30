#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
set -eu
PORT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TREE=${1:?Usage: apply-luci-patches.sh /path/to/openwrt-checkout}
TREE=$(realpath "$TREE")

FEED="$TREE/feeds/luci"
STAMP="$FEED/.tyfza1-luci-patches"
REV=$(git -C "$FEED" rev-parse HEAD 2>/dev/null || echo untracked)
KEY=$(
	{
		printf '%s\n' "$REV"
		cat "$PORT"/luci-patches/*.patch
	} | python3 -c 'import hashlib, sys; print(hashlib.sha256(sys.stdin.buffer.read()).hexdigest())'
)
if [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$KEY" ]; then
	exit 0
fi
for change in "$PORT"/luci-patches/*.patch; do
	if ! git -C "$FEED" apply --reverse --check "$change" 2>/dev/null; then
		git -C "$FEED" apply --check "$change"
		git -C "$FEED" apply "$change"
	fi
done
printf '%s\n' "$KEY" > "$STAMP"
