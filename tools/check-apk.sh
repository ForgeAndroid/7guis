#!/bin/sh
# Host-side structural checks. No Android tools required.
set -eu
apk=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unzip -tq "$apk"
unzip -Z1 "$apk" > "$tmp/entries"
if grep -q '^assets/licenses/' "$tmp/entries"; then
    echo "License files belong in META-INF/NOTICE" >&2
    exit 1
fi
unzip -p "$apk" META-INF/NOTICE > "$tmp/NOTICE"
license=$(dirname "$0")/../LICENSE
head -c "$(wc -c < "$license")" "$tmp/NOTICE" | cmp - "$license"
grep -Fxq 'androidmeta' "$tmp/NOTICE"
for f in classes.dex AndroidManifest.xml resources.arsc res/drawable/icon.png; do
    grep -Fxq "$f" "$tmp/entries"
done
unzip -p "$apk" classes.dex > "$tmp/classes.dex"
test "$(head -c 3 "$tmp/classes.dex")" = dex
! grep -q '^lib/' "$tmp/entries" || exit 1
if command -v dexdump >/dev/null; then
    dexdump -d "$tmp/classes.dex" > "$tmp/disassembly"
    grep -Fq 'Main.increment:()V' "$tmp/disassembly"
    grep -Fq 'Main.convert:()V' "$tmp/disassembly"
    ! grep -q 'PUBLIC NATIVE' "$tmp/disassembly" || exit 1
fi
if command -v apksigner >/dev/null; then
    apksigner verify --verbose --min-sdk-version 29 "$apk"
fi
if command -v zipalign >/dev/null; then
    zipalign -c -P 16 4 "$apk"
fi
