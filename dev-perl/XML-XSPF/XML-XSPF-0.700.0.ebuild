# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet in Slim/Formats/Playlists/XSPF.pm.
# Autor ist Dan Sully (CPAN: DANIEL), urspruenglich LMS-/SlimServer-Entwickler.
# LMS lieferte 0.5 mit, auf CPAN aktuell ist 0.7.
DIST_AUTHOR=DANIEL
DIST_VERSION=0.7
inherit perl-module

DESCRIPTION="API for reading & writing XSPF Playlists"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-perl/Class-Accessor-0.200.0
	>=dev-perl/HTML-Parser-1.300.0
	>=dev-perl/TimeDate-2.200.0
	>=dev-perl/XML-Parser-2.300.0
	>=dev-perl/XML-Writer-0.600.0
"
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
"
