# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
EAPI=8

DESCRIPTION="Rockchip DDR initialization input for the RG DS Plus U-Boot build"
HOMEPAGE="https://github.com/rockchip-linux/rkbin"
COMMIT=3e288fe814e059dd06833495f845cab04ac20a5c
FIRMWARE="rk3568_ddr_1560MHz_v${PV}.bin"
DISTFILE="${FIRMWARE%.bin}-${COMMIT}.bin"
SRC_URI="
	https://raw.githubusercontent.com/rockchip-linux/rkbin/${COMMIT}/bin/rk35/${FIRMWARE} -> ${DISTFILE}
	https://raw.githubusercontent.com/rockchip-linux/rkbin/${COMMIT}/LICENSE -> rkbin-${COMMIT}-LICENSE
"
S="${WORKDIR}"
LICENSE="Rockchip-rkbin"
SLOT="${PV}"
KEYWORDS="~arm64"
RESTRICT="strip"

src_unpack() {
	: # The input is an unmodified firmware file, not an archive.
}

src_install() {
	insinto "/usr/lib/${PN}/${PV}"
	newins "${DISTDIR}/${DISTFILE}" "${FIRMWARE}"
	newdoc "${DISTDIR}/rkbin-${COMMIT}-LICENSE" LICENSE
	docompress -x "/usr/share/doc/${PF}"
}
