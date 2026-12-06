#!/bin/bash
# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
set -euo pipefail

cd "$(dirname "$0")/.."
commit=93fe0fa1095165053613c08f640e6a34122776ae
legacy=c445081a59518f37d9776e5412dd7b14910696f7
version=7.3.5
base="sys-kernel/rg-sp-rocknix-kernel/files/$version"
inventory=docs/rg-sp-7.3.5-upstream-files.tsv
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
curl -fsSL "https://api.github.com/repos/ROCKNIX/distribution/git/trees/$commit?recursive=1" > "$scratch/tree.json"
jq -e '.truncated == false' "$scratch/tree.json" > /dev/null
printf 'local_path\tupstream_path\tsha256\tcommit\n' > "$scratch/inventory"

fetch() {
    local source=$1 target=$2 revision=$3
    mkdir -p "$(dirname "$target")"
    curl -fsSL "https://raw.githubusercontent.com/ROCKNIX/distribution/$revision/$source" > "$scratch/file"
    cp "$scratch/file" "$target"
    printf '%s\t%s\t%s\t%s\n' "$target" "$source" "$(sha256sum "$target" | cut -d' ' -f1)" "$revision" >> "$scratch/inventory"
}

while IFS= read -r source; do
    case "$source" in
        projects/ROCKNIX/packages/linux/patches/*)
            target="$base/patches/${source#projects/ROCKNIX/packages/linux/patches/}" ;;
        packages/linux/patches/default/*)
            target="$base/patches/default/${source##*/}" ;;
        projects/ROCKNIX/devices/H700/patches/linux/*)
            target="$base/patches/H700/${source##*/}" ;;
        *) exit 1 ;;
    esac
    fetch "$source" "$target" "$commit"
done < <(jq -r '.tree[] | select(.type == "blob") | .path | select(test("^projects/ROCKNIX/packages/linux/patches/(mainline|rocknix-joypad|7[.]3)/.*[.]patch$|^packages/linux/patches/default/.*[.]patch$|^projects/ROCKNIX/devices/H700/patches/linux/.*[.]patch$"))' "$scratch/tree.json" | LC_ALL=C sort)
fetch projects/ROCKNIX/devices/H700/linux/linux.aarch64.conf "$base/linux.aarch64.conf" "$commit"
fetch projects/ROCKNIX/devices/H700/linux/dts/allwinner/sun50i-h700-anbernic-rg-sp.dts "$base/sun50i-h700-anbernic-rg-sp.dts" "$commit"
# The pinned joypad uses input-polldev, as on the accepted DS Plus build.
fetch projects/ROCKNIX/packages/linux/patches/mainline/0002-input-add-input-polldev-driver.patch "$base/patches/legacy/0002-input-add-input-polldev-driver.patch" "$legacy"
mv "$scratch/inventory" "$inventory"
