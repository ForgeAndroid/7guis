#!/bin/sh
set -eu
asm=$1
dex=$2
meta=$(realpath "$3")
signer=$4
lib=$5
abi=$6
sdk=$7
package=$8
name=$9
shift 9
apk=$1
bionic=$2

stage=$(mktemp -d .zig-cache/apk.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/lib/$abi" "$stage/res/drawable"
cp "$lib" "$stage/lib/$abi/lib$name.so"
mkdir -p "$stage/META-INF"
{
    cat LICENSE
    printf '\n%s\n\n' 'androidmeta'
    cat "$meta/LICENSE" "$meta/NOTICE"
    printf '\n%s\n\n' 'JNI bindings'
    cat "$meta/output/zig/jni/LICENSE-2.0.txt"
    printf '\n%s\n\n' 'zig-bionic'
    cat "$bionic/LICENSE"
    # Retain the individual redistribution notices from the CRT sources.
    for file in "$bionic"/crt/*; do
        if grep -q 'Copyright (C)' "$file"; then
            basename "$file"
            sed -n '1,/\*\//p' "$file"
        fi
    done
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
    zip -qX9 unsigned.apk AndroidManifest.xml classes.dex "lib/$abi/lib$name.so" res/drawable/icon.png META-INF/NOTICE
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
