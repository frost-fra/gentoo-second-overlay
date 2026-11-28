# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Benoetigt von media-sound/lyrionmusicserver >= 9.2 (bis 9.1 im LMS-Tarball
# unter CPAN/ mitgeliefert, ab 9.2 nicht mehr, siehe LMS #1640).
# Von LMS verwendet in Slim/Networking/SimpleWS.pm und Slim/Plugin/WebSocket.
# LMS ersetzt Protocol::WebSocket::Frame durch eine eigene, gepatchte Kopie
# (lib/Protocol/WebSocket/Frame.pm, basiert auf genau dieser Version 0.26).
DIST_AUTHOR=VTI
DIST_VERSION=0.26
inherit perl-module

DESCRIPTION="WebSocket protocol"

LICENSE="|| ( Artistic GPL-1+ )"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	virtual/perl-Digest-SHA
	virtual/perl-MIME-Base64
	virtual/perl-Scalar-List-Utils
	virtual/perl-Encode
"
BDEPEND="${RDEPEND}
	virtual/perl-ExtUtils-MakeMaker
	>=dev-perl/Module-Build-Tiny-0.35.0
"
