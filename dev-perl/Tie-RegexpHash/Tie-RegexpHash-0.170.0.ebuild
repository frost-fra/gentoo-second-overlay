# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet u.a. in Slim/Formats/RemoteMetadata.pm, steht in modules.conf (>= 0.13).
# LMS lieferte 0.13 mit, auf CPAN aktuell ist 0.17 (gleiche API).
DIST_AUTHOR=ALTREUS
DIST_VERSION=0.17
inherit perl-module

DESCRIPTION="Use regular expressions as hash keys"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64"

# Laut META.json nur Perl-Kernmodule als Laufzeit-Abhaengigkeit (in dev-lang/perl enthalten)
RDEPEND=""
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
"
