# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet in Slim/Networking/Async/Socket/HTTPSSocks.pm (SOCKS-Proxy)
DIST_AUTHOR=OLEG
DIST_VERSION=0.74
inherit perl-module

DESCRIPTION="Provides a way to create socks (4 or 5) client or server"

LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="~amd64"

# Laut META.json nur Perl-Kernmodule als Laufzeit-Abhaengigkeit (in dev-lang/perl enthalten)
RDEPEND=""
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
"
