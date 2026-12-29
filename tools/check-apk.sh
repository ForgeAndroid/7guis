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
grep -Fxq 'zig-bionic' "$tmp/NOTICE"
grep -Fq 'Apache License' "$tmp/NOTICE"
for f in classes.dex AndroidManifest.xml resources.arsc res/drawable/icon.png; do
    grep -Fxq "$f" "$tmp/entries"
done
unzip -p "$apk" classes.dex > "$tmp/classes.dex"
test "$(head -c 3 "$tmp/classes.dex")" = dex
test "$(grep -c '^lib/' "$tmp/entries")" = 1
so=$(grep -E '^lib/(arm64-v8a|x86_64)/libseven\.so$' "$tmp/entries")
unzip -p "$apk" "$so" > "$tmp/seven.so"
readelf -Whld --dyn-syms "$tmp/seven.so" > "$tmp/elf"
case "$so" in
    lib/arm64-v8a/*) grep -q 'Machine:.*AArch64' "$tmp/elf" ;;
    lib/x86_64/*) grep -q 'Machine:.*X86-64' "$tmp/elf" ;;
esac
# Keep the native boundary explicit. Counter and temperature are DEX only.
methods="Main_dateKey Main_dateLabel Main_bookingError Main_confirmation
Main_tick Main_elapsedText Main_durationText
Main_changeContact Main_contactRow Main_contactName Main_selectedRow Main_canAdd
Main_setupBoard Main_boardAction Main_editCell Main_resizeCircle
Board_onDraw Board_onTouchEvent"
printf '%s\n' $methods | LC_ALL=C sort > "$tmp/expected"
awk '/GLOBAL +DEFAULT +[0-9]+ +Java_dev_forgeandroid_seven_/ {
    sub(/^Java_dev_forgeandroid_seven_/, "", $NF)
    print $NF
}' "$tmp/elf" | LC_ALL=C sort > "$tmp/exports"
diff -u "$tmp/expected" "$tmp/exports"
if command -v dexdump >/dev/null; then
    dexdump -d "$tmp/classes.dex" > "$tmp/disassembly"
    awk -F "'" '
        /Class descriptor/ { cls=$2; sub(/^.*\//, "", cls); sub(/;$/, "", cls) }
        /name +:/ { name=$2 }
        /PUBLIC NATIVE/ { print cls "_" name }
    ' "$tmp/disassembly" | LC_ALL=C sort > "$tmp/natives"
    diff -u "$tmp/exports" "$tmp/natives"
    grep -Fq 'Landroid/app/DatePickerDialog$OnDateSetListener;' "$tmp/disassembly"
    grep -Fq 'Main.onDateSet:(Landroid/widget/DatePicker;III)V' "$tmp/disassembly"
    grep -Fq 'Main.increment:()V' "$tmp/disassembly"
    grep -Fq 'Main.convert:()V' "$tmp/disassembly"
    test "$(grep -Fc 'Ljava/lang/System;.loadLibrary:' "$tmp/disassembly")" = 1
fi
awk '/^  LOAD / { n++; if ($NF != "0x4000" && $NF != "0x10000") exit 1 } END { if (!n) exit 1 }' "$tmp/elf"
for system in c; do
    grep -Fq "Shared library: [lib$system.so]" "$tmp/elf"
done
echo "$so passed JNI, ABI and alignment checks"
if command -v apksigner >/dev/null; then
    apksigner verify --verbose --min-sdk-version 29 "$apk"
fi
if command -v zipalign >/dev/null; then
    zipalign -c -P 16 4 "$apk"
fi
