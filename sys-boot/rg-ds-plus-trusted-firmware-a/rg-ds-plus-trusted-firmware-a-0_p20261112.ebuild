# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
EAPI=8
inherit toolchain-funcs

DESCRIPTION="Source-built RK3568 Trusted Firmware-A BL31 for the Anbernic RG DS Plus"
HOMEPAGE="https://www.trustedfirmware.org/projects/tf-a/"
COMMIT=a881364e03b0c5b3a8c00f20ad6fbdda53a57031
DTC_COMMIT=8f48565e5cfedc74d3f7512f1e0188e9d85dc1de
SRC_URI="
	https://github.com/ARM-software/arm-trusted-firmware/archive/${COMMIT}.tar.gz -> tf-a-${COMMIT}.tar.gz
	https://github.com/dgibson/dtc/archive/${DTC_COMMIT}.tar.gz -> dtc-${DTC_COMMIT}.tar.gz
"
S="${WORKDIR}/arm-trusted-firmware-${COMMIT}"
LICENSE="BSD BSD-2 ISC Apache-2.0-with-LLVM-exceptions"
SLOT="0"
KEYWORDS="~arm64"
BDEPEND="app-arch/xz-utils"

src_prepare() {
	default
	cp -a "${WORKDIR}/dtc-${DTC_COMMIT}/." contrib/dtc/ || die
}

src_compile() {
	emake PLAT=rk3568 ARCH=aarch64 CROSS_COMPILE="${CHOST}-" \
		CC="$(tc-getCC)" LD="$(tc-getLD)" AR="$(tc-getAR)" \
		OC="$(tc-getOBJCOPY)" OD="$(tc-getOBJDUMP)" \
		CFLAGS="-ffat-lto-objects" LDFLAGS="" bl31
}

src_install() {
	insinto "/usr/lib/${PN}/${PVR}"
	doins build/rk3568/release/bl31/bl31.elf
	dodoc docs/license.rst
	dodoc -r licenses
	dodoc contrib/dtc/BSD-2-Clause
	newdoc lib/compiler-rt/LICENSE.TXT compiler-rt-LICENSE.TXT
	# Carry complete notices for the actual compiled C, assembly and headers.
	find build/rk3568/release -name '*.d' -type f -exec cat {} + |
		awk '{ for (i = 1; i <= NF; i++) if ($i !~ /[:\\]$/) print $i }' |
		LC_ALL=C sort -u > "${T}/build-inputs.list" || die
	tar -cJf "${T}/build-inputs.tar.xz" -T "${T}/build-inputs.list" || die
	dodoc "${T}/build-inputs.tar.xz"
	docompress -x "/usr/share/doc/${PF}"
}
