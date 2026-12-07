#!/bin/bash
# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT

set -euo pipefail

root=${1:?Usage: check-package.sh INSTALL_ROOT KERNEL_RELEASE}
release=${2:?Usage: check-package.sh INSTALL_ROOT KERNEL_RELEASE}
artifacts="$root/usr/lib/rg-ds-plus-rocknix-kernel/$release"
modules="$root/lib/modules/$release"

for name in Image config System.map Module.symvers rk3568-anbernic-rg-ds-plus.dtb; do
    test -s "$artifacts/$name"
done

# ARM64 Image magic is at byte 56, independent of the host architecture.
test "$(od -An -tx1 -j56 -N4 "$artifacts/Image" | tr -d ' \n')" = 41524d64
test "$(fdtget -t s "$artifacts/rk3568-anbernic-rg-ds-plus.dtb" / model)" = 'Anbernic RG DS Plus'
test "$(fdtget -t s "$artifacts/rk3568-anbernic-rg-ds-plus.dtb" / compatible)" = 'anbernic,rg-ds-plus rockchip,rk3568'
grep -Fxq 'CONFIG_INITRAMFS_SOURCE=""' "$artifacts/config"
grep -Fxq 'CONFIG_EXTRA_FIRMWARE=""' "$artifacts/config"
grep -Fxq 'CONFIG_DRM_ROCKCHIP=y' "$artifacts/config"
grep -Fxq 'CONFIG_DRM_PANFROST=m' "$artifacts/config"
grep -Fxq 'CONFIG_RTW88_8821CS=m' "$artifacts/config"
grep -Fxq 'CONFIG_USB_NET_AX88179_178A=y' "$artifacts/config"
grep -Fxq 'CONFIG_EXT4_FS=y' "$artifacts/config"
if [[ $release != 7.0.2-mono-rgdsplus-rocknix-r0 && $release != 7.0.2-mono-rgdsplus-rocknix-r1 ]]; then
    grep -Fxq 'CONFIG_FB_SIMPLE=y' "$artifacts/config"
fi
if [[ $release == 7.0.2-mono-rgdsplus-rocknix-r0 ]]; then
    test ! -e "$modules/build" && test ! -L "$modules/build"
else
    test -L "$modules/build"
    test "$(readlink "$modules/build")" = "/usr/src/linux-$release"
    build="$root/usr/src/linux-$release"
    test -s "$build/Module.symvers"
    test -s "$build/include/linux/input-polldev.h"
    test "$(cat "$build/include/config/kernel.release")" = "$release"
fi
test ! -e "$modules/source" && test ! -L "$modules/source"
if [[ $release == 7.3.5-mono-rgdsplus-rocknix-r0 || $release == 7.3.5-mono-rgdsplus-rocknix-r1 ]]; then
    kernel_package=rg-ds-plus-rocknix-kernel-7.3.5
    joypad_package=rocknix-joypad-0_p20261001-r3
    if [[ $release == 7.3.5-mono-rgdsplus-rocknix-r1 ]]; then
        kernel_package+=-r1
        joypad_package=rocknix-joypad-0_p20261001-r4
        test "$(fdtget -t u "$artifacts/rk3568-anbernic-rg-ds-plus.dtb" /gpio-keys-hall/lid-switch debounce-interval)" = 0
    fi
    for path in COPYING LICENSES/preferred/GPL-2.0 LICENSES/exceptions/Linux-syscall-note; do
        notice="$root/usr/share/doc/$kernel_package/$path"
        test -s "$notice" || test -s "$notice.gz" || test -s "$notice.bz2"
    done
    if [[ -f $modules/extra/rocknix-singleadc-joypad.ko ]]; then
        notice="$root/usr/share/doc/$joypad_package/COPYING"
        test -s "$notice" || test -s "$notice.gz" || test -s "$notice.bz2"
    fi
fi

for name in modules.dep modules.alias modules.dep.bin modules.alias.bin; do
    test -s "$modules/$name"
done

wifi="$modules/kernel/drivers/net/wireless/realtek/rtw88/rtw88_8821cs.ko"
test -s "$wifi"
test "$(od -An -tx1 -j18 -N2 "$wifi" | tr -d ' \n')" = b700
vermagic=$(modinfo -F vermagic "$wifi")
test "${vermagic%% *}" = "$release"
modprobe --dirname "$root" --set-version "$release" --show-depends rtw88_8821cs > /dev/null
if [[ -f $modules/extra/rocknix-singleadc-joypad.ko ]]; then
    modprobe --dirname "$root" --set-version "$release" --show-depends rocknix-singleadc-joypad > /dev/null
fi
