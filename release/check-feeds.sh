#!/bin/sh
# Copyright (c) 2026 Orangeyoo <Orangeyoo@50848>
# Feeds must sit exactly on the commits in release/pins/feeds.lock, with only
# the release/patches/feeds/<name> changes applied on top.
set -eu
cd "$(dirname "$0")/.."
rc=0
LOCK=release/pins/feeds.lock
# Without this a missing lock file made the loop below run zero times and pass.
[ -r "$LOCK" ] || { echo "check-feeds: $LOCK missing or unreadable"; exit 1; }
tmp=$(mktemp -d /tmp/check-feeds.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
grep -v '^#' "$LOCK" | while read -r name url commit; do
	[ -n "$name" ] || continue
	d=feeds/$name
	head=$(git -C "$d" rev-parse HEAD 2>/dev/null || echo none)
	if [ "$head" != "$commit" ]; then
		echo "check-feeds: $name at $head, expected $commit"; exit 1
	fi
	# Rebuild the expected state from scratch - the pinned commit plus the
	# release patches, applied exactly as release/feeds.sh applies them - and
	# compare the whole tree. Comparing the names of the changed files only
	# (up to 1.1.3) let any extra edit to an already patched file pass.
	p=$tmp/$name
	mkdir -p "$p"
	git -C "$d" archive "$commit" | tar -x -C "$p"
	for x in release/patches/feeds/"$name"/*.patch; do
		[ -f "$x" ] || continue
		patch -d "$p" -p1 -s --no-backup-if-mismatch < "$x" || {
			echo "check-feeds: $name: $(basename "$x") does not apply to $commit"; exit 1; }
	done
	if ! diff -qr -x .git "$p" "$d" > "$tmp/$name.diff"; then
		echo "check-feeds: $name worktree differs from $commit + release/patches/feeds/$name:"
		head -n 20 "$tmp/$name.diff" | sed 's/^/  /'
		exit 1
	fi
	echo "check-feeds: $name OK $commit"
done || rc=1
exit $rc
