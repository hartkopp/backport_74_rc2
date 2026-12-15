#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
#
# Refresh the minimal configs in configs/ against the current stable trees:
# check out origin/linux-X.Y.y, run 'make olddefconfig' on the config and
# copy the result back to configs/linux-X.Y.y.config.
#
# Usage: scripts/refresh-configs.sh [-e OPT]... [-d OPT]... <linux-tree> [<X.Y> ...]
#
#   -e OPT        enable CONFIG_OPT before olddefconfig (e.g. -e INET),
#                 dependencies are resolved by olddefconfig
#   -d OPT        disable CONFIG_OPT before olddefconfig
#   <linux-tree>  path to the local linux-stable git tree
#   <X.Y> ...     stable versions, default: all configs/linux-*.config
#
# Environment (defaults in brackets):
#   OBJ   build output directory used for the config run [/ramdisk]
#
# The tree must not have uncommitted changes. It is left on a detached
# HEAD at the last processed origin/linux-X.Y.y; build-branch.sh recreates
# its test branches anyway. Review the result with 'git diff configs/'.

set -e

opts=()
while getopts "e:d:" opt; do
	case $opt in
	e) opts+=(--enable "$OPTARG") ;;
	d) opts+=(--disable "$OPTARG") ;;
	*) sed -n '4,21p' "$0"; exit 1 ;;
	esac
done
shift $((OPTIND - 1))

if [ $# -lt 1 ]; then
	sed -n '4,21p' "$0"
	exit 1
fi

tree=$1
shift
repo=$(cd "$(dirname "$0")/.." && pwd)
OBJ=${OBJ:-/ramdisk}

if [ $# -gt 0 ]; then
	versions=$*
else
	versions=$(cd "$repo/configs" && ls linux-*.y.config |
		   sed 's/linux-//; s/\.y\.config$//' | sort -V)
fi

[ -d "$OBJ" ] || { echo "no build directory $OBJ"; exit 1; }

cd "$tree"
if ! git diff --quiet || ! git diff --cached --quiet; then
	echo "$tree has uncommitted changes, aborting"
	exit 1
fi

for v in $versions; do
	cfg=$repo/configs/linux-$v.y.config
	ref=origin/linux-$v.y
	if [ ! -f "$cfg" ]; then
		echo "=== linux-$v.y: no $cfg, skipped"
		continue
	fi
	if ! git rev-parse -q --verify "$ref" >/dev/null; then
		echo "=== linux-$v.y: no $ref in $tree, skipped"
		continue
	fi

	echo "=== linux-$v.y ($(git log -1 --format='%h %s' "$ref"))"
	git checkout -q --detach "$ref"

	cp "$cfg" "$OBJ/.config"
	if [ ${#opts[@]} -gt 0 ]; then
		scripts/config --file "$OBJ/.config" "${opts[@]}"
	fi
	make -s O="$OBJ" olddefconfig
	cp "$OBJ/.config" "$cfg"

	echo "    $(grep -E '^(# )?CONFIG_INET[ =]' "$cfg")"
done

echo
echo "=== changes (review with: git -C $repo diff configs/)"
git -C "$repo" diff --stat -- configs/
