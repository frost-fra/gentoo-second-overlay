# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

PROJECT="faad2"
COMMIT="8cde9ff6dfc63f1c8d334790eef471a6a7393fcd"

DESCRIPTION="Logitech patched AAC/ALAC audio decoder (faad) for Lyrion Music Server"
HOMEPAGE="https://www.audiocoding.com/faad2.html https://github.com/ralph-irving/faad2"
SRC_URI="https://github.com/ralph-irving/${PROJECT}/archive/${COMMIT}.tar.gz -> ${P}-${COMMIT:0:8}.tar.gz"
S="${WORKDIR}/${PROJECT}-${COMMIT}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~arm ~ppc ~x86"
IUSE="digitalradio"
RESTRICT="mirror"

DOCS=( AUTHORS ChangeLog NEWS README TODO )

# LMS sucht Hilfsprogramme (Slim::Utils::Misc::findbin) u.a. in $Bin/Bin,
# also /opt/lyrionmusicserver/Bin. Nach /usr/bin darf faad nicht, das wuerde
# mit media-libs/faad2 kollidieren.
LMS_BINDIR="/opt/lyrionmusicserver/Bin"

src_prepare() {
	default

	mv configure.in configure.ac || die

	# Im ALAC-Patch von Slim Devices heisst der Prototyp in audio.h
	# write_audio_file_rawS, die Funktion in audio.c (und der Aufruf in
	# main.c) aber write_audio_file_raw. Bis GCC 13 nur eine Warnung
	# (implizite Deklaration), ab GCC 14 ein Fehler.
	sed -i -e 's/\<write_audio_file_rawS\>/write_audio_file_raw/' frontend/audio.h || die
	grep -q '^int write_audio_file_raw(' frontend/audio.h \
		|| die "Prototyp write_audio_file_raw in frontend/audio.h nicht gefunden"

	sed -i -e 's:iquote :I:' libfaad/Makefile.am || die

	# Statisch linken: die Bibliotheken werden nicht installiert und sollen
	# nicht mit media-libs/faad2 kollidieren
	sed -e 's:libfaad.la:.libs/libfaad.a:' \
	    -e 's:libmp4ff.la:.libs/libmp4ff.a -lm:' \
	    -i frontend/Makefile.am || die

	eautoreconf
}

src_configure() {
	local myconf=(
		--without-xmms
		--enable-static
		$(use_with digitalradio drm)
	)

	econf "${myconf[@]}"
}

src_install() {
	exeinto "${LMS_BINDIR}"
	doexe frontend/faad
	einstalldocs
}

pkg_postinst() {
	elog "faad liegt in ${LMS_BINDIR}. Nach dem Neustart von Lyrion Music Server"
	elog "sollten unter Server-Einstellungen > Dateiarten die AAC/ALAC-Regeln"
	elog "aus der convert.conf mit dem Dekoder faad waehlbar sein."
}
