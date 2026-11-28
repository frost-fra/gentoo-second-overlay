# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet in Slim/Networking/Async/Socket/HTTPS.pm
DIST_AUTHOR=OLEG
DIST_VERSION=0.15
inherit perl-module

DESCRIPTION="Non-blocking HTTPS client"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-perl/IO-Socket-SSL-0.980.0
	dev-perl/Net-HTTP
"
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
"
