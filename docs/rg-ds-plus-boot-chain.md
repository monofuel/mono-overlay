# RG DS Plus source-built boot chain

This is the next test candidate for the existing Gentoo OS card. It builds
U-Boot and BL31 from source, boots Linux 7.3.5 from the existing ext4 root,
and retains the stock partition table and working 7.0.2-r3 FIT for recovery.
The first handheld boot on 2026-12-02 reached Linux 7.3.5, Wi-Fi/SSH and the
normal launcher, with both DSI outputs active and the expected input/audio/GPU/
Bluetooth devices registered. Monofuel confirmed it works, feels substantially
faster/smoother and shows kernel logs much sooner. Individual controls/audio,
charging and repeat-boot checks were not separately reported. The old FIT and
off-card loader backup are retained for recovery.

## Packages and source inputs

| Package | Input | License |
| --- | --- | --- |
| `sys-boot/rg-ds-plus-rocknix-u-boot-2026.01` | U-Boot 2026.01 with pinned ROCKNIX patches and a Gentoo boot command | GPL-2 plus aggregated component notices |
| `sys-boot/rg-ds-plus-trusted-firmware-a-0_p20261112` | TF-A `a881364e03b0c5b3a8c00f20ad6fbdda53a57031`, RK3568 BL31 | BSD and compatible notices retained from actual inputs |
| TF-A's libfdt input | dtc submodule `8f48565e5cfedc74d3f7512f1e0188e9d85dc1de` | BSD-2 alternative |
| `sys-firmware/rg-ds-plus-rkbin-ddr-1.26` | Unmodified `rk3568_ddr_1560MHz_v1.26.bin` from rkbin `3e288fe814e059dd06833495f845cab04ac20a5c` | Rockchip-rkbin; binary use/copy/distribution permitted, reverse engineering restricted |
| `sys-kernel/rg-ds-plus-rocknix-kernel-7.3.5` | Linux 7.3.5 with ROCKNIX/local changes | GPL-2; original file notices retained |
| `sys-kernel/rocknix-joypad-0_p20261001-r3` | Existing validated controller source, built for the new kernel | GPL-2+ |

U-Boot's combined image includes the separately executable DDR input and the
source-built BL31. It is not a completely libre boot chain. DDR bytes are
fetched from the pinned upstream location; they are not in this repository.
The original Rockchip notice accompanies both the DDR and combined U-Boot
packages. BL31's compiled-input notices accompany the latter too. Packaging
never writes card sectors, changes boot entries or reboots the device.

The ROCKNIX reference is `3dc0f2978aed6dbedffa389c1bad42b8dbe8f19f`.
[The licensing audit](rg-ds-plus-boot-chain-licensing.md) covers imported
commits, component notices, corrections and corresponding-source delivery.
[Import inventory](rg-ds-plus-7.3.5-upstream-files.tsv) records each copied
file, checksum and source commit. `tools/import-rg-ds-plus-rocknix.sh` refreshes
only those pinned inputs; it does not fetch boot binaries into Git.

## Kernel choices

The newer ROCKNIX patch set brings the current generic DSI driver, Wi-Fi,
Goodix touchscreen and amplifier changes. Its audio-graph duplicate-port
reference fix replaces that part of our old patch; a small local patch retains
endpoint reference balancing. Our stock-verified panel packet semantics are
retained, as is visible fbcon output. No unmeasured video-port phase patch or
automatic panel-timing tuner is included.

ROCKNIX now uses a different controller/inputplumber layout. This candidate
keeps our tested board description, input-polldev API and controller module,
and separately backports the upstream 1.5 A charging correction. This avoids
changing every button alongside the boot chain. The new joypad package has its
own slot, so the existing r3 kernel's controller package can remain installed.

## Prepare and test later

First install the new kernel, matching joypad and bootloader packages. Keep
`7.0.2-r3` and the older joypad installed. Apply monorig's secret-free
`tools/rg_ds_plus_kernel.nim` runtime configuration before activation: it
recognizes both kernels and preserves Wi-Fi credentials and existing apps.
The new loader still uses the established root PARTUUID, not a remembered
`mmcblk` number. It searches only partition 6 on MMC devices for that identity,
then reads `/boot/mono-rgds/extlinux/extlinux.conf` from that ext4 filesystem.
It does not persist an MMC environment or boot an unrelated card's OS.

Use monobake's `tools/rg_ds_plus_chain.nim` to prepare and verify an offline
bundle from the installed kernel and U-Boot artifact directories. Its explicit
activation command takes the identified OS card's **boot partition**, validates
the live hostname/CID, root and loader partition geometry, stages the versioned
root-filesystem files, then changes only the raw loader area. It never reboots.
Operational commands and recovery are in
[monobake's guide](https://github.com/monofuel/monobake/blob/master/docs/rg-ds-plus-kernel-testing.md).

The loader write starts at 32 KiB and stops before `misc` at 12 MiB. The GPT,
`misc`, existing FIT at 16 MiB, root filesystem and game card are excluded.
The actual loader baseline and candidate are retained before writing, and a
readback failure restores the baseline immediately. A later boot failure needs
Monofuel's card-reader recovery; restoring the captured loader boots the old
FIT again. Copy the activation directory off the card before the first reboot.

The new DTB marks the source-built boot chain. Monorig skips the old two-second
vendor display-reset workaround only for that marked new-kernel path. An
unmarked new-kernel boot keeps the recovery cycle; the tested old kernel's
behavior is preserved. Whether the new chain eliminates grey startup output
is still a physical acceptance question.

First acceptance: visible logs, correct root/kernel identity, Wi-Fi/SSH,
clean top/bottom displays, controls, touch, normal audio, charging and a repeat
boot. Compare boot milestones with the old process-start baseline of 16.45s;
that number is not a power-button-to-menu measurement.

Offline qualification includes cross-built packages, matching joypad/module
checks, boot-image layout and component notices, and synthetic activation and
rollback tests. The pinned patch inventory intentionally duplicates some older
imports and exceeds pkgcheck's FILESDIR size recommendation; those inventory
warnings are retained rather than changing upstream bytes.

## Lid-wake revision (December 6)

`rg-ds-plus-rocknix-kernel-7.3.5-r1` adds the upstream
[Hall-sensor debounce correction](https://github.com/ROCKNIX/distribution/pull/3727)
from `23842a6ffa5d9221a729b380d6a27d47c2b23ad6`, adapted to our retained
standalone Plus DTS. `debounce-interval = <0>` avoids relying on a GPIO debounce
clock that stops during deep suspend with source-built TF-A. The GPIO remains
an `SW_LID` wake source on opening. No display timing, firmware or bootloader
change is included. The companion joypad revision is `0_p20261001-r4`.

Both packages use separate revision slots so the accepted r0 kernel/module
can remain installed during qualification. Original imported inputs and their
hash inventory remain unchanged; the adaptation is a separate r1 patch.
Original author/commit and the DTS's GPL-2.0+ OR MIT license are retained; this
kernel uses the GPLv2 alternative. No third-party work is relicensed MIT.

Monobake can prepare an explicitly selected r1 bundle and `stage` its verified
versioned kernel/DTB/extlinux files using the existing source bootloader.
Kernel-only staging validates the existing OS card/root/runtime and does not
write any raw loader sector. Keep `extlinux-before.conf` for rollback. Kernel
PM callback serialization and lid policy are userspace concerns, documented
in [mono-retro](https://github.com/monofuel/mono-retro/blob/master/docs/lid-suspend.md).
