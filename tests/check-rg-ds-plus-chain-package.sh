#!/bin/bash
# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
set -euo pipefail
root=${1:?Usage: check-rg-ds-plus-chain-package.sh INSTALL_ROOT}
loader="$root/usr/lib/rg-ds-plus-rocknix-u-boot/2026.01"
firmware="$root/usr/lib/rg-ds-plus-trusted-firmware-a/0_p20261112"
ddr="$root/usr/lib/rg-ds-plus-rkbin-ddr/1.26/rk3568_ddr_1560MHz_v1.26.bin"

for name in idbloader.img u-boot.itb u-boot-rockchip.bin config; do test -s "$loader/$name"; done
test "$(od -An -tc -N4 "$loader/u-boot-rockchip.bin" | tr -d ' \n')" = RKNS
test "$(stat -c %s "$loader/u-boot-rockchip.bin")" -le $((12 * 1024 * 1024 - 32768))
test "$(od -An -tx1 -j18 -N2 "$firmware/bl31.elf" | tr -d ' \n')" = b700
for setting in ENV_IS_NOWHERE CMD_SYSBOOT ROCKCHIP_RK8XX_DISABLE_BOOT_ON_POWERON; do
    grep -Fxq "CONFIG_$setting=y" "$loader/config"
done
grep -Fxq 'CONFIG_BOOTDELAY=0' "$loader/config"
grep -Fq '614e0000-0000-4b53-8000-1d28000054a9' "$loader/config"
grep -Fq '/boot/mono-rgds/extlinux/extlinux.conf' "$loader/config"
! grep -Fxq 'CONFIG_ENV_IS_IN_MMC=y' "$loader/config"

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
dd if="$loader/u-boot-rockchip.bin" of="$scratch/idb" bs=1 count="$(stat -c %s "$loader/idbloader.img")" status=none
cmp "$scratch/idb" "$loader/idbloader.img"
dd if="$loader/u-boot-rockchip.bin" of="$scratch/itb" bs=512 skip=$((16384 - 64)) status=none
cmp "$scratch/itb" "$loader/u-boot.itb"
test "$(fdtget -t s "$loader/u-boot.itb" /images/atf-1 type)" = firmware
test "$(fdtget -t s "$loader/u-boot.itb" /images/atf-1 arch)" = arm64
for path in \
    "rg-ds-plus-rocknix-u-boot-2026.01/build-inputs.tar.xz" \
    "rg-ds-plus-rocknix-u-boot-2026.01/Intel.txt" \
    "rg-ds-plus-rocknix-u-boot-2026.01/Unicode-DFS-2016.txt" \
    "rg-ds-plus-rkbin-ddr-1.26/LICENSE" \
    "rg-ds-plus-trusted-firmware-a-0_p20261112/build-inputs.tar.xz" \
    "rg-ds-plus-trusted-firmware-a-0_p20261112/compiler-rt-LICENSE.TXT" \
    "rg-ds-plus-rocknix-u-boot-2026.01/rg-ds-plus-rkbin-ddr-1.26/LICENSE" \
    "rg-ds-plus-rocknix-u-boot-2026.01/rg-ds-plus-trusted-firmware-a-0_p20261112/build-inputs.tar.xz" \
    "rg-ds-plus-rocknix-u-boot-2026.01/rg-ds-plus-trusted-firmware-a-0_p20261112/compiler-rt-LICENSE.TXT"; do
    test -s "$root/usr/share/doc/$path" || test -s "$root/usr/share/doc/$path.gz" || test -s "$root/usr/share/doc/$path.bz2"
done
tar -tJf "$root/usr/share/doc/rg-ds-plus-rocknix-u-boot-2026.01/build-inputs.tar.xz" > "$scratch/source-notices"
for path in lib/binman.c include/capitalization.h lib/tiny-printf.c; do
    grep -Fxq "$path" "$scratch/source-notices"
done
test -s "$ddr"
# No package installs a boot entry or writes device-specific raw sectors.
test ! -e "$root/boot/mono-rgds"
