#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
#
# Run scripts/build-branch.sh for all stable branches and print a summary.
#
# Usage: scripts/build-all.sh [-e] [-r <round>] <linux-tree> [<X.Y> ...]
#
#   -e            build after each patch of the series
#   -r <round>    take the patches from <round>/linux-X.Y.y (e.g. round2)
#   <X.Y> ...     stable versions, default: all branches of the round
#
# The base of each test branch is origin/linux-X.Y.y. Build logs are
# written to build-X.Y.log in the current directory.

each=
round=
while getopts "er:" opt; do
	case $opt in
	e) each=-e ;;
	r) round=$OPTARG ;;
	*) sed -n '4,13p' "$0"; exit 1 ;;
	esac
done
shift $((OPTIND - 1))

if [ $# -lt 1 ]; then
	sed -n '4,13p' "$0"
	exit 1
fi

tree=$1
shift
script=$(cd "$(dirname "$0")" && pwd)/build-branch.sh
repo=$(cd "$(dirname "$0")/.." && pwd)
if [ $# -gt 0 ]; then
	versions=$*
else
	versions=$(cd "$repo/${round:+$round/}." && ls -d linux-*.y | sed 's/linux-//; s/\.y$//' | sort -V | tr '\n' ' ')
fi
logdir=$(pwd)

trap 'echo; echo "=== interrupted, restart with the same command"; exit 130' INT

declare -A result
for v in $versions; do
	echo "=== linux-$v.y (log: $logdir/build-$v.log)"
	if "$script" $each ${round:+-r "$round"} "$tree" "$v" > "$logdir/build-$v.log" 2>&1; then
		result[$v]=OK
	else
		result[$v]=FAILED
		# leave a clean tree for the next branch
		git -C "$tree" am --abort 2>/dev/null
	fi
	echo "    ${result[$v]}"
	grep -E 'warning:|error:' "$logdir/build-$v.log" | sed 's/^/    /' || true
done

echo
echo "=== summary"
for v in $versions; do
	printf '%-14s %s\n' "linux-$v.y" "${result[$v]}"
done
