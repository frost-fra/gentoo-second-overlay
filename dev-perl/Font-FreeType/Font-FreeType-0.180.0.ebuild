# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DIST_AUTHOR=DMOL
DIST_VERSION=0.18
inherit perl-module

DESCRIPTION="Read font files and render glyphs from Perl using FreeType2"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64 ~x86"

RDEPEND="
	media-libs/freetype:2
"
DEPEND="
	media-libs/freetype:2
"
# Devel-CheckLib und File-Which werden schon von Makefile.PL geladen
BDEPEND="
	dev-perl/Devel-CheckLib
	dev-perl/File-Which
	virtual/perl-ExtUtils-MakeMaker
	test? ( dev-perl/Test-Warnings )
"
