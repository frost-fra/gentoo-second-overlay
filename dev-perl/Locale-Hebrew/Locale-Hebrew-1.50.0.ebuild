# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DIST_AUTHOR=AUDREYT
DIST_VERSION=1.05
inherit perl-module

DESCRIPTION="Bidirectional Hebrew support"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64 ~x86"

BDEPEND="
	virtual/perl-ExtUtils-MakeMaker
"

PATCHES=(
	"${FILESDIR}/Locale-Hebrew-1.05-modern-perl-and-gcc.patch"
)
