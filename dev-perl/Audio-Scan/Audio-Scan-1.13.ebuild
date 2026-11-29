# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Ab Version 1.13 wird Audio::Scan von LMS-Community auf CPAN veroeffentlicht
# (Autor ELBRUS). Statt des git-Checkouts holt der perl-module Helper den
# Release-Tarball ueber mirror://cpan:
#   mirror://cpan/authors/id/E/EL/ELBRUS/Audio-Scan-1.13.tar.gz
#
# Hinweis: Audio::Scan >= 1.13 liefert mehrwertige ID3-TXXX/WXXX-Frames als
# Array-Referenz. LMS 9.1.x kommt damit noch nicht zurecht (abgesichert erst in
# LMS 9.2.0, #1571). Diese Version deshalb erst zusammen mit LMS >= 9.2 verwenden.
DIST_AUTHOR=ELBRUS
DIST_VERSION=1.13
inherit perl-module

DESCRIPTION="Fast C metadata and tag reader for all common audio file formats"
HOMEPAGE="https://github.com/LMS-Community/Audio-Scan https://metacpan.org/dist/Audio-Scan"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

BDEPEND="
	virtual/perl-ExtUtils-MakeMaker
"

PERL_RM_FILES=(
	"t/02pod.t"
	"t/03podcoverage.t"
	"t/04critic.t"
)

src_compile() {
	mymake=(
		"OPTIMIZE=${CFLAGS}"
	)
	perl-module_src_compile
}
