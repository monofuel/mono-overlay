#!/bin/bash
# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
set -euo pipefail

root=${1:?Usage: check-rg-sp-modern-package.sh INSTALL_ROOT}
release=7.3.5-mono-rgsp-rocknix-r0
kernel="$root/usr/lib/rg-sp-rocknix-kernel/$release"
modules="$root/lib/modules/$release"
for file in Image config System.map Module.symvers sun50i-h700-anbernic-rg-sp.dtb; do
    test -s "$kernel/$file"
done
test "$(od -An -tx1 -j56 -N4 "$kernel/Image" | tr -d ' \n')" = 41524d64
test "$(fdtget -t s "$kernel/sun50i-h700-anbernic-rg-sp.dtb" / model)" = 'Anbernic RG-SP'
for setting in EXT4_FS EFI_PARTITION MMC_SUNXI USB_NET_AX88179_178A \
    DEVTMPFS DEVTMPFS_MOUNT INPUT_POLLDEV UEVENT_HELPER DRM_SUN4I \
    DRM_FBDEV_EMULATION FRAMEBUFFER_CONSOLE; do
    grep -Fxq "CONFIG_$setting=y" "$kernel/config"
done
for setting in RTW88_8821CS DRM_PANEL_MIPI; do
    grep -Fxq "CONFIG_$setting=m" "$kernel/config"
done
for file in modules.dep modules.dep.bin modules.alias modules.alias.bin; do
    test -s "$modules/$file"
done
for file in kernel/drivers/net/wireless/realtek/rtw88/rtw88_8821cs.ko extra/rocknix-singleadc-joypad.ko; do
    test "$(od -An -tx1 -j18 -N2 "$modules/$file" | tr -d ' \n')" = b700
    vermagic=$(modinfo -F vermagic "$modules/$file")
    test "${vermagic%% *}" = "$release"
done
for name in rtw88_8821cs panel_mipi rocknix_singleadc_joypad; do
    modprobe --dirname "$root" --set-version "$release" --show-depends "$name" > /dev/null
done
