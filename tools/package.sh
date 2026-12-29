#!/bin/sh
set -eu
asm=$1
dex=$2
meta=$(realpath "$3")
signer=$4
sdk=$5
package=$6
name=$7
apk=$8

stage=$(mktemp -d .zig-cache/apk.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/res/drawable"
mkdir -p "$stage/META-INF"
{
    cat LICENSE
    printf '\n%s\n\n' 'androidmeta'
    cat "$meta/LICENSE" "$meta/NOTICE"
} > "$stage/META-INF/NOTICE"
cp android/icon.png "$stage/res/drawable/"
cp android/*.asm android/*.inc "$stage/"
ln -s "$(realpath shared)" "$stage/shared"
ln -s "$(realpath examples)" "$stage/examples"
ln -s "$(realpath "$dex")" "$stage/dex"
ln -s "$meta/output/fasmg" "$stage/api"
printf "MIN_SDK = %s\nAPP_PACKAGE := '%s'\nLIBRARY := '%s'\n" "$sdk" "$package" "$name" > "$stage/config.inc"

"$asm" "$stage/main.asm" "$stage/classes.dex"
"$asm" "$stage/manifest.asm" "$stage/AndroidManifest.xml"
"$asm" "$stage/resources.asm" "$stage/resources.arsc"
(
    cd "$stage"
    # First entry, 30-byte header + 14-byte name, no extra fields. Android
    # requires resources.arsc to be uncompressed and four-byte aligned.
    zip -qX0 unsigned.apk resources.arsc
    zip -qX9 unsigned.apk AndroidManifest.xml classes.dex res/drawable/icon.png META-INF/NOTICE
)

umask 077
mkdir -p .keys
(
    flock 9
    if [ ! -e .keys/debug ]; then
        mkdir "$stage/key"
        "$signer" keygen -k "$stage/key/key.pk8" -c "$stage/key/cert.der" -n debug -d 3650
        mv "$stage/key" .keys/debug
    fi
) 9>.keys/lock
"$signer" sign -i "$stage/unsigned.apk" -o "$apk" -k .keys/debug/key.pk8 -c .keys/debug/cert.der -s v2
