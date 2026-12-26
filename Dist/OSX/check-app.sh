#!/bin/bash
# Checks that Lugaru.app is universal, signed and self-contained
set -euo pipefail

app=${1:?usage: check-app.sh path/to/Lugaru.app}
bin=$app/Contents/MacOS/lugaru

lipo "$bin" -verify_arch x86_64 arm64
codesign --verify --strict --verbose=2 "$app"
test -d "$app/Contents/Resources/Data"

for arch in x86_64 arm64; do
    libs=$(otool -arch "$arch" -L "$bin" | awk '/compatibility version/ {print $1}')
    test -n "$libs"
    if outside=$(grep -vE '^(/System/Library|/usr/lib)/' <<<"$libs"); then
        printf 'error: %s links to non-system libraries:\n%s\n' "$arch" "$outside" >&2
        exit 1
    fi
done

"$bin" --version
echo "OK: $app"
