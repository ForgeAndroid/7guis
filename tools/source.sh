#!/bin/sh
# Run only on a Zig cache miss. Use the developer's existing Git credentials.
set -eu
repo=$1
rev=$2
dest=$3
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git init -q "$tmp"
git -C "$tmp" fetch -q --depth=1 "https://github.com/$repo.git" "$rev"
test "$(git -C "$tmp" rev-parse FETCH_HEAD)" = "$rev"
git -C "$tmp" archive --format=tar "$rev" > "$tmp/source.tar"
mkdir -p "$dest"
tar -xf "$tmp/source.tar" -C "$dest"
