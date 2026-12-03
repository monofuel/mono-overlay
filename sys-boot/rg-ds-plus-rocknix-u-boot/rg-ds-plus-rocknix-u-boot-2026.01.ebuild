# Copyright 2026 mono-overlay contributors
# SPDX-License-Identifier: MIT
EAPI=8
PYTHON_COMPAT=( python3_{12..14} )
inherit python-any-r1 toolchain-funcs

DESCRIPTION="Source-built U-Boot and SPL for the Anbernic RG DS Plus"
HOMEPAGE="https://www.u-boot.org/"
SRC_URI="https://github.com/u-boot/u-boot/archive/v${PV}.tar.gz -> u-boot-${PV}.tar.gz"
S="${WORKDIR}/u-boot-${PV}"
LICENSE="GPL-2 BSD BSD-2 LGPL-2.1 LGPL-2.1+ BZIP2 eCos-2.0 Intel Unicode-DFS-2016 ISC Apache-2.0-with-LLVM-exceptions Rockchip-rkbin"
SLOT="${PV}"
KEYWORDS="~arm64"
DEPEND="
	=sys-boot/rg-ds-plus-trusted-firmware-a-0_p20261112-r0
	=sys-firmware/rg-ds-plus-rkbin-ddr-1.26-r0
"
BDEPEND="
	${PYTHON_DEPS}
	$(python_gen_any_dep 'dev-python/pyelftools[${PYTHON_USEDEP}] dev-python/setuptools[${PYTHON_USEDEP}]')
	dev-lang/swig
	dev-libs/openssl
	net-libs/gnutls
	sys-devel/bison
	sys-devel/flex
"

python_check_deps() {
	python_has_version "dev-python/pyelftools[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/setuptools[${PYTHON_USEDEP}]"
}

src_prepare() {
	eapply "${FILESDIR}/${PV}/"*.patch
	eapply_user
}

uboot_make() {
	emake ARCH=arm CROSS_COMPILE="${CHOST}-" \
		CC="$(tc-getCC)" LD="$(tc-getLD)" AR="$(tc-getAR)" \
		NM="$(tc-getNM)" OBJCOPY="$(tc-getOBJCOPY)" OBJDUMP="$(tc-getOBJDUMP)" \
		HOSTCC="$(tc-getBUILD_CC)" HOSTCXX="$(tc-getBUILD_CXX)" HOSTSTRIP=true \
		PYTHON="${PYTHON}" PYTHON3="${PYTHON}" \
		BL31="${ESYSROOT}/usr/lib/rg-ds-plus-trusted-firmware-a/0_p20261112/bl31.elf" \
		ROCKCHIP_TPL="${ESYSROOT}/usr/lib/rg-ds-plus-rkbin-ddr/1.26/rk3568_ddr_1560MHz_v1.26.bin" \
		CONFIG_MKIMAGE_DTC_PATH=scripts/dtc/dtc "$@"
}

src_configure() {
	uboot_make quartz64-a-rk3566_defconfig
	# Search only the retained Gentoo root partition, never another card's OS.
	scripts/config --disable ENV_IS_IN_MMC || die
	scripts/config --enable ENV_IS_NOWHERE || die
	scripts/config --set-val BOOTDELAY 0 || die
	scripts/config --enable USE_BOOTCOMMAND || die
	scripts/config --enable CMD_SYSBOOT || die
	scripts/config --set-str BOOTCOMMAND 'for devnum in 1 0 2; do if mmc dev ${devnum}; then if mmc rescan; then if part uuid mmc ${devnum}:6 rootpart; then if test ${rootpart} = 614e0000-0000-4b53-8000-1d28000054a9; then sysboot mmc ${devnum}:6 any ${scriptaddr} /boot/mono-rgds/extlinux/extlinux.conf; fi; fi; fi; fi; done; echo Gentoo boot failed' || die
	uboot_make olddefconfig
}

src_compile() {
	uboot_make
}

src_install() {
	insinto "/usr/lib/${PN}/${PVR}"
	doins idbloader.img u-boot.itb u-boot-rockchip.bin
	newins .config config
	dodoc README
	dodoc -r Licenses
	dodoc "${FILESDIR}/notices/"*.txt
	# Preserve in-tree source notices for the actual target compiler inputs.
	# Kbuild records them separately from command lines and host-tool inputs.
	find . -name '*.cmd' -type f -exec awk -v cc="$(tc-getCC)" '
		FNR == 1 { target = index($0, ":= " cc " ") > 0 }
		target && /^source_/ { print $3 }
		target && /^[[:space:]]+[.a-zA-Z0-9_\/+\-]+[[:space:]]*\\?$/ { print $1 }
	' {} + | LC_ALL=C sort -u > "${T}/compiler-inputs.list" || die
	local input
	while IFS= read -r input; do
		case "${input}" in /*|../*) continue ;; esac
		[[ -f ${input} ]] && printf '%s\n' "${input}"
	done < "${T}/compiler-inputs.list" > "${T}/build-inputs.list"
	[[ -s ${T}/build-inputs.list ]] || die "Missing target compiler input records"
	tar -cJf "${T}/build-inputs.tar.xz" -T "${T}/build-inputs.list" || die
	dodoc "${T}/build-inputs.tar.xz"
	docompress -x "/usr/share/doc/${PF}/build-inputs.tar.xz"
	# The boot image aggregates the source-built BL31 and separately licensed DDR input.
	dodoc -r "${ESYSROOT}/usr/share/doc/rg-ds-plus-trusted-firmware-a-0_p20261112"
	dodoc -r "${ESYSROOT}/usr/share/doc/rg-ds-plus-rkbin-ddr-1.26"
	docompress -x "/usr/share/doc/${PF}/rg-ds-plus-rkbin-ddr-1.26"
	docompress -x "/usr/share/doc/${PF}/rg-ds-plus-trusted-firmware-a-0_p20261112/build-inputs.tar.xz"
}

pkg_postinst() {
	elog "Bootloader artifacts installed under /usr/lib/${PN}/; no card sectors were written."
	elog "Use monobake's explicit preparation and activation tool for the retained Gentoo card."
}
