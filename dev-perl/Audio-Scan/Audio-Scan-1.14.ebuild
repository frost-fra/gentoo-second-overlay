# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Ab Version 1.13 wird Audio::Scan von LMS-Community auf CPAN veroeffentlicht
# (Autor ELBRUS). Der perl-module Helper holt den Release-Tarball ueber
# mirror://cpan.
#
# Hinweis: Audio::Scan >= 1.13 liefert mehrwertige ID3-TXXX/WXXX-Frames als
# Array-Referenz. LMS 9.1.x kommt damit noch nicht zurecht (abgesichert erst in
# LMS 9.2.0, #1571). Diese Version deshalb nur zusammen mit LMS >= 9.2 verwenden.
DIST_AUTHOR=ELBRUS
DIST_VERSION=1.14
inherit perl-module

DESCRIPTION="Fast C metadata and tag reader for all common audio file formats"
HOMEPAGE="https://github.com/LMS-Community/Audio-Scan https://metacpan.org/dist/Audio-Scan"

# Audio::Scan selbst ist GPL-2+, dazu kommen uebernommene Quelldateien
# (siehe COPYING.* im Tarball): mpc/ape/pstdint (BSD), pinttypes (BSD-2),
# ape (MIT), md5 (ZLIB)
LICENSE="GPL-2+ BSD BSD-2 MIT ZLIB"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	virtual/zlib:=
"
DEPEND="
	virtual/zlib:=
"
BDEPEND="
	virtual/perl-ExtUtils-MakeMaker
	test? (
		dev-perl/Test-Warn
	)
"

PERL_RM_FILES=(
	"t/02pod.t"
	"t/03podcoverage.t"
	"t/04critic.t"
)

src_prepare() {
	# Makefile.PL laedt seit 1.14 ExtUtils::MakeMaker::CPANfile, aber nur um die
	# Abhaengigkeiten aus der cpanfile zu lesen. Die stehen hier in BDEPEND,
	# das normale ExtUtils::MakeMaker reicht deshalb aus.
	sed -i -e 's/^use ExtUtils::MakeMaker::CPANfile.*$/use ExtUtils::MakeMaker;/' \
		Makefile.PL || die

	perl-module_src_prepare
}
