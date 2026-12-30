#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
set -eu
PORT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TREE=${1:?Usage: test_release_inputs.sh /path/to/openwrt-checkout}
TREE=$(realpath "$TREE")

lock_uboot=$(python3 "$PORT/port/tools/project_paths.py" --field uboot-version)
make_uboot=$(sed -n 's/^PKG_VERSION:=//p' "$TREE/package/boot/uboot-tools/Makefile" | head -n 1)
if [ "$lock_uboot" != "$make_uboot" ]; then
	echo "sources.lock uboot_tools $lock_uboot != OpenWrt uboot-tools $make_uboot" >&2
	exit 1
fi
echo "Release input versions OK: u-boot $lock_uboot"
