#!/bin/bash
# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
set -euo pipefail

cd "$(dirname "$0")/.."
commit=3dc0f2978aed6dbedffa389c1bad42b8dbe8f19f
legacy=c445081a59518f37d9776e5412dd7b14910696f7
version=7.3.5
base="sys-kernel/rg-ds-plus-rocknix-kernel/files/$version"
inventory=docs/rg-ds-plus-7.3.5-upstream-files.tsv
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
        projects/ROCKNIX/devices/RK3566/patches/linux/*)
            target="$base/patches/RK3566/${source##*/}" ;;
        *) exit 1 ;;
    esac
    fetch "$source" "$target" "$commit"
done < <(jq -r '.tree[] | select(.type == "blob") | .path | select(test("^projects/ROCKNIX/packages/linux/patches/(mainline|mainline-rockchip|default|7[.]3)/.*[.]patch$|^projects/ROCKNIX/devices/RK3566/patches/linux/.*[.]patch$"))' "$scratch/tree.json" | LC_ALL=C sort)
fetch projects/ROCKNIX/packages/linux-drivers/generic-dsi/sources/panel-generic-dsi.c "$base/panel-generic-dsi.c" "$commit"
fetch projects/ROCKNIX/devices/RK3566/linux/linux.aarch64.conf "$base/linux.aarch64.conf" "$commit"
# Retain the validated controls instead of importing ROCKNIX's inputplumber migration.
for name in rk3568-anbernic-rg-ds-plus.dts rk3568-anbernic-rg-ds.dts rk3566-powkiddy-rk2023.dtsi; do
    fetch "projects/ROCKNIX/devices/RK3566/linux/dts/rockchip/$name" "$base/dts/$name" "$legacy"
done
fetch projects/ROCKNIX/packages/linux/patches/mainline/0002-input-add-input-polldev-driver.patch "$base/patches/legacy/0002-input-add-input-polldev-driver.patch" "$legacy"
for name in 001-fix-defconfig.patch 002-boot-order.patch; do
    fetch "projects/ROCKNIX/devices/RK3566/packages/u-boot-Specific/patches/$name" "sys-boot/rg-ds-plus-rocknix-u-boot/files/2026.01/$name" "$commit"
done
fetch packages/tools/u-boot/patches/0001-libfdt-Fix-build-with-swig-4-5-0.patch sys-boot/rg-ds-plus-rocknix-u-boot/files/2026.01/0003-libfdt-swig.patch "$commit"
mv "$scratch/inventory" "$inventory"
