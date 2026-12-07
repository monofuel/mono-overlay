# RG DS Plus boot-chain licensing audit — 2026-12-02

This reviews the **December 2 U-Boot/BL31/Linux 7.3.5 candidate**, including
imported commits, local adaptations and the five prepared binary packages.
It does not clear stock Anbernic images, every overlay package, an entire
Gentoo image, or unrelated ROCKNIX artwork/firmware for redistribution.

The overlay's original recipes/tools/docs remain MIT. That license does not
relicense upstream kernel, U-Boot, firmware or imported patches.

## Imported commits and patches

[The input inventory](rg-ds-plus-7.3.5-upstream-files.tsv) pins **59 imported
files** by exact upstream repository path, commit and SHA256.
[The per-file review](rg-ds-plus-7.3.5-license-audit.tsv) records the licensing
basis, preserved embedded commit IDs/authors and every patch target. Patches
without mail headers remain exact upstream diffs; their provenance comes from
the inventory rather than invented authorship or sign-offs.

- Existing Linux file changes retain their source licenses. Every reviewed
  target permits GPLv2 use: GPL-2.0-only, GPL-2.0-or-later, or a compatible
  dual-license alternative. No imported patch removes an existing copyright
  or license notice. Linux's enclosing license covers files without a local
  SPDX tag; see [Linux's license rules][linux-license].
- Copied Plus/DS/RK2023 DTS files retain `GPL-2.0+ OR MIT`; this kernel uses
  the GPLv2 alternative. The generic DSI driver retains its GPLv2 SPDX and
  ROCKNIX/Purism copyrights. New input-polldev and AW87391 code explicitly uses
  GPL-2.0-only; the new RGB20 Pro DTS retains its dual-license declaration.
- The X35s DTS addition has no in-file SPDX. Its author/mail header remains,
  and ROCKNIX's explicit original-software GPLv2 grant supplies the permission.
  This is a repository-level grant, not an assertion that the file had a
  missing SPDX supplied by its author. The current configuration file uses
  the same software grant. [The exact pinned statement](rg-ds-plus-7.3.5-software-license.txt)
  is retained separately from ROCKNIX's general noncommercial/share-alike
  wording. We import software, not logos/themes under that general wording.
- U-Boot patches modify GPLv2-or-later board code/configuration and a
  `GPL-2.0+ OR BSD-2-Clause` libfdt binding. The original libfdt commit authors
  and sign-offs are retained; no new sign-off is fabricated.
- Local endpoint/panel patches remain separately identified GPL-2.0-only
  modifications. The charging change explicitly credits **Ivan Khamraev** and
  [his original commit][charge-commit], with our adaptation to the legacy Plus
  DTS stated. It is not presented as a newly invented mono-overlay fix.

The new input inventory was hash-checked again during this audit. Local patch
headers/attribution changed, not the imported upstream payloads.

## Compiled packages and notices

| Component | License handling |
| --- | --- |
| Linux kernel/in-tree modules | GPLv2 combined work; original source notices and compatible alternatives retained. Package carries `COPYING` **and its referenced `LICENSES/` texts**, including the syscall exception. |
| External joypad | GPL-2.0-or-later source headers and ROCKNIX/Hardkernel credits retained. Package carries GPLv2 text and complete small module source/header/Makefile with original notices. |
| U-Boot/SPL | GPLv2 combined work, with compatible component terms retained. All upstream `Licenses/` texts installed, plus missing standalone Intel/Unicode texts and an archive of actual target compiler source/header inputs. |
| TF-A BL31 | Source-built separate firmware. BSD-3-Clause/BSD-2-Clause/ISC and compiler-rt Apache-2.0-with-LLVM-exceptions; complete actual compiled inputs, license documents and LLVM exception text accompany the package and combined boot package. |
| Rockchip DDR initialization | Proprietary `Rockchip-rkbin`, **not MIT/GPL/open source**. Unmodified binary at exact pinned hash; upstream notice matches byte-for-byte in the overlay and package. It permits binary distribution while restricting reverse engineering and notice removal. |

The actual U-Boot target compiler dependency records were reviewed, including
SPL. In-tree notices include GPLv2 variants, BSD-2/3, LGPL-2.1 variants,
bzip2-1.0.6, eCos-2.0, Intel and Unicode-DFS-2016. The ebuild now identifies
these component terms rather than listing just GPL/BSD. eCos and Intel retain
upstream identifiers; they are deprecated SPDX names, not missing permission.

There are **944 distinct in-tree compiler inputs** in the qualified build;
the installed `build-inputs.tar.xz` preserves their original notices. This is
an intentionally conservative compiler-input inventory, not a claim that
all referenced header code survives linker garbage collection. Host-only
build dependencies such as Python/OpenSSL/GnuTLS are not bundled into the
boot image. Neither U-Boot nor SPL's linker map selects a libgcc archive member
in this build. Full upstream source remains available beside the binaries;
the small input archive is not a substitute for corresponding source.

U-Boot, source-built BL31 and the DDR program are separately executable
components packaged together. The DDR notice is not imposed on U-Boot source;
GPLv2 does not grant permission to reverse engineer that separate blob.

Intel and Unicode license texts were retrieved from SPDX license-list-data
commit `b8d6af45ad2fcfed61bb85a8ad068aa4a77eadf9` (the last change to these
texts) and compared to the official [Intel][intel] and [Unicode][unicode]
texts. eCos's full notice is copied unchanged from U-Boot v2026.01; see the
[license and exception][ecos]. Gentoo's scoped license identifiers retain
these exact notices; no third-party work is relabeled MIT.

## Corresponding source and binary distribution

The private prepared bundle under
`/mnt/shared/Anbernic/rg-ds-plus-boot-refresh-2026-12-02/` includes:

- Exact Linux, U-Boot, TF-A, dtc and joypad source archives; original DDR file
  and notice; no reliance solely on a future written offer or a moving branch.
- Exact overlay snapshot containing patches, configs and build recipes, plus
  monobake source and the secret-free runtime integration source.
- The new audit report/inventory, component notices, selected verification
  logs and checksums for the actual delivered files.

For a future public binary release, distribute the matching source/patch/config
snapshots and notices alongside each binary, preserve the per-file license
alternatives, and retain the DDR notice if redistributing that input. The
prepared bundle is private; no kernel/boot binary or whole-OS redistribution
claim is made by publishing the overlay's recipes. Separate Wi-Fi/Bluetooth/
amp firmware still has its own provenance and is outside this audit.

## Corrections and verification

The audit found packaging omissions, not a need to change the project's MIT
license: explicit kernel GPL texts and joypad notices were incomplete, Intel/
Unicode texts were absent from U-Boot's generic license directory, and the
charging backport lacked its named upstream author. These have been corrected.

Regenerated packages were installed into the isolated builder root and checked
for the new notices, source records, existing payload/layout/module contracts
and matching runtime hashes. Kernel Image, combined U-Boot and joypad module
hashes remain identical to the pre-audit candidates. Physical boot acceptance
is still outstanding; no handheld/card was changed for this licensing review.

[linux-license]: https://docs.kernel.org/process/license-rules.html
[charge-commit]: https://github.com/ROCKNIX/distribution/commit/1b3a97497a15c7b817d5cab701368773076d06c6
[intel]: https://spdx.org/licenses/Intel.html
[unicode]: https://spdx.org/licenses/Unicode-DFS-2016.html
[ecos]: https://spdx.org/licenses/eCos-2.0.html

## December 6 lid-wake follow-up

The r1 local DTS patch credits Noxwell's upstream
`23842a6ffa5d9221a729b380d6a27d47c2b23ad6` ([PR #3727](https://github.com/ROCKNIX/distribution/pull/3727)).
It adapts the single Hall-sensor debounce property from ROCKNIX's shared `.dtsi`
to the retained Plus `.dts`. That target already declares GPL-2.0+ OR MIT;
its original declaration is preserved and the kernel uses the GPLv2 option.
The local patch describes the adaptation, retains the upstream author/commit
and adds no fabricated sign-off. r1 recipes remain our MIT packaging; kernel
and joypad license declarations and installed notices are unchanged.
