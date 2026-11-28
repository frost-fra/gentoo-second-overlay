# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet in Slim/Utils/Network.pm (Ifconfig('list')).
# LMS lieferte 0.14 mit, auf CPAN aktuell ist 0.26 (gleiche API fuer 'list').
# Das Modul ruft /sbin/ifconfig auf, daher sys-apps/net-tools.
DIST_AUTHOR=MTHURN
DIST_VERSION=0.26
inherit perl-module

DESCRIPTION="Unified way to configure network interfaces (wrapper for ifconfig/ip)"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-perl/Net-Netmask
	sys-apps/net-tools
"
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
"
