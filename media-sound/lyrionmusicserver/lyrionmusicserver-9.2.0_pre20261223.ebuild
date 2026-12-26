# Copyright 2022 gordonb3 <gordon@bosvangennip.nl>
# Distributed under the terms of the GNU General Public License v2
#
# $Header$

EAPI="7"

inherit systemd


MY_PN="${PN/-bin}"
# ${PV} statt ${PVR}: die Gentoo-Revision (-r1, -r2, ...) gehoert nicht in die Versionsnummer
MY_PV="${PV/_*}"
MY_PF="${MY_PN}-${MY_PV}"

# Vorab-Version (_pre<Datum>) von LMS 9.2.0 aus dem Zweig public/9.2.
# Es gibt noch keinen Release-Tarball und keinen Tag, deshalb wird ein fester
# Commit als GitHub-Snapshot verwendet. Das Datum im Namen des ebuilds ist das
# Datum dieses Commits. Fuer einen neueren Stand: Commit, Datum, LMS_REVISION und
# LMS_BUILDDATE anpassen und das ebuild entsprechend umbenennen.
LMS_COMMIT="d2e9658ecc0f13c67ae3ab1e242d3fd3ee5e9539"
# Inhalt von revision.txt (erzeugt upstream beim Release-Build): Unix-Zeit und Datum des Commits
LMS_REVISION="1798066432"
LMS_BUILDDATE="Mi Dez 23 22:53:52 UTC 2026"

SRC_URI="https://github.com/LMS-Community/slimserver/archive/${LMS_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/slimserver-${LMS_COMMIT}"
HOMEPAGE="https://lyrion.org"

KEYWORDS="~amd64"
DESCRIPTION="Lyrion Music Server (streaming audio server)"
LICENSE="${MY_PN}"
RESTRICT="bindist mirror"
SLOT="0"
IUSE="systemd mp3 alac wavpack flac ogg aac mac freetype"

EXTRALANGS="he"
# Nicht LANG als Schleifenvariable verwenden: das wuerde die Locale-Variable
# LANG ueberschreiben ("setlocale: LC_COLLATE: cannot change locale (he)")
for _l10n in ${EXTRALANGS}; do
	IUSE="${IUSE} l10n_${_l10n}"
done
unset _l10n

# Installation dependencies.
DEPEND="
	acct-user/${MY_PN}
	acct-group/${MY_PN}
	!media-sound/squeezecenter
	!media-sound/squeezeboxserver
	!media-sound/${MY_PN}-bin
	!media-sound/logitechmediaserver
	app-arch/unzip
	dev-lang/nasm
"

# Runtime dependencies.
# Ab LMS 9.2 liefert upstream keine Perl-Module mehr mit (LMS #1640: der
# "noCPAN"-Tarball enthaelt weder CPAN/ noch lib/). Alle Module kommen daher aus
# Gentoo-Paketen. Ermittelt am Snapshot 87bb7b41 mit lms-deps-report.pl
# (welche Module LMS in CPAN/ und lib/ mitlieferte, welche Gentoo-Pakete sie
# enthalten) und lms-used-modules.pl (welche Module der LMS-Code selbst laedt).
# Nur direkt verwendete Pakete stehen hier, ihre Abhaengigkeiten zieht Portage.
# Zusaetzlich muessen alle Module aus modules.conf enthalten sein: LMS prueft sie
# beim Start (Slim/bootstrap.pm) und bricht sonst ab, auch wenn der Code sie nur
# indirekt nutzt (z.B. JSON::XS::VersionOneAndTwo, SQL::Abstract, Class::Inspector).
# Bewusst nicht aufgenommen (optional, Debugging oder nur Windows/macOS):
#   DBIx-Migration (LMS nutzt eine eigene, veraenderte Kopie, siehe LMS_LIB_KEEP),
#   PAR, Devel-Leak, DateTime-TimeZone, Tk (nur Tie::Watch zum Debuggen)
# mp3: media-sound/mpg123 ist seit der Paketaufteilung nur noch ein Metapaket
# (mpg123-base + mpg123-output-plugins). LMS dekodiert nur nach stdout
# (mpg123 -q -s) und braucht keine Ausgabe-Plugins; int-quality gibt es
# nur noch in mpg123-base.
RDEPEND="
	|| ( >=dev-lang/perl-5.38.2-r3[perl_features_ithreads] <dev-lang/perl-5.38.2-r3[ithreads] )
	virtual/logger
	dev-db/sqlite

	>=dev-perl/Audio-Scan-1.13
	>=dev-perl/Class-XSAccessor-1.190.0
	dev-perl/Class-C3-XS
	dev-perl/DBD-SQLite
	dev-perl/DBI
	dev-perl/Digest-SHA1
	dev-perl/EV
	dev-perl/Encode-Detect
	dev-perl/HTML-Parser
	dev-perl/IO-AIO
	dev-perl/IO-Interface
	dev-perl/Image-Scale[gif,jpeg,png]
	dev-perl/JSON-XS
	dev-perl/Linux-Inotify2
	dev-perl/MP3-Cut-Gapless
	dev-perl/Sub-Name
	dev-perl/Template-Toolkit[gd]
	dev-perl/XML-Parser
	dev-perl/YAML-LibYAML

	dev-perl/AnyEvent
	dev-perl/AnyEvent-AIO
	dev-perl/Archive-Zip
	dev-perl/CGI
	dev-perl/Carp-Clan
	dev-perl/Class-Accessor
	dev-perl/Class-Inspector
	dev-perl/Class-Data-Inheritable
	dev-perl/DBIx-Class
	dev-perl/Data-Dump
	dev-perl/Data-URIEncode
	dev-perl/Exporter-Lite
	dev-perl/File-BOM
	dev-perl/File-Copy-Recursive
	dev-perl/File-Next
	dev-perl/File-ReadBackwards
	dev-perl/File-Slurp
	dev-perl/File-Which
	dev-perl/HTTP-Cookies
	dev-perl/HTTP-Daemon
	dev-perl/HTTP-Date
	dev-perl/HTTP-Message
	dev-perl/IO-Socket-SSL
	dev-perl/IO-String
	dev-perl/JSON-XS-VersionOneAndTwo
	dev-perl/Log-Dispatch
	dev-perl/Log-Log4perl
	dev-perl/Net-HTTP
	dev-perl/Net-IPv4Addr
	dev-perl/Net-UPnP
	dev-perl/Path-Class
	dev-perl/Proc-Background
	dev-perl/SOAP-Lite
	dev-perl/SQL-Abstract
	dev-perl/Text-Unidecode
	dev-perl/Tie-Cache-LRU
	dev-perl/Tie-Cache-LRU-Expires
	dev-perl/Tie-IxHash
	dev-perl/Tie-LLHash
	dev-perl/TimeDate
	dev-perl/URI
	dev-perl/URI-Find
	dev-perl/UUID-Tiny
	dev-perl/XML-Simple
	dev-perl/libwww-perl

	dev-perl/IO-Socket-Socks
	dev-perl/Net-HTTPS-NB
	dev-perl/Net-Ifconfig-Wrapper
	dev-perl/Protocol-WebSocket
	dev-perl/Tie-RegexpHash
	dev-perl/XML-XSPF

	l10n_he? ( dev-perl/Locale-Hebrew )
	mp3? ( media-sound/lame
		media-sound/mpg123-base[int-quality]
	)
	wavpack? ( media-sound/wavpack )
	flac? (
		media-libs/flac
		media-sound/sox[flac]
	)
	ogg? ( media-sound/sox[ogg] )
	aac? ( media-libs/slim-faad )
	alac? ( media-libs/slim-faad )
	mac? ( media-sound/mac )
	freetype? ( dev-perl/Font-FreeType )
"

RUN_UID=${MY_PN}
RUN_GID=${MY_PN}

# Installation target locations
BINDIR="/opt/${MY_PN}"
DATADIR="/var/lib/${MY_PN}"
CACHEDIR="${DATADIR}/cache"
USRPLUGINSDIR="${DATADIR}/Plugins"
SVRPLUGINSDIR="${CACHEDIR}/InstalledPlugins"
CLIENTPLAYLISTSDIR="${DATADIR}/ClientPlaylists"
PREFSDIR="${DATADIR}/preferences"
LOGDIR="/var/log/${MY_PN}"
SVRPREFS="${PREFSDIR}/server.prefs"

# Old Squeezebox Server file locations
SBS_PREFSDIR="/etc/squeezeboxserver/prefs"
SBS_SVRPREFS="${SBS_PREFSDIR}/server.prefs"
SBS_VARLIBDIR="/var/lib/squeezeboxserver"
SBS_SVRPLUGINSDIR="${SBS_VARLIBDIR}/cache/InstalledPlugins"
SBS_USRPLUGINSDIR="${SBS_VARLIBDIR}/Plugins"

# Original preferences location from the Squeezebox overlay
R1_PREFSDIR="/etc/${MY_PN}"

# Reihenfolge ist wichtig: part_2 setzt auf den Proxy-Patch fuer HTTP.pm auf.
# hide_music_by_genre (Seite "Musik ausblenden") kommt nach allen anderen Patches.
# Entfallen gegenueber 9.1.1:
#   replace_UUID-Tiny_with_Data-UUID - UUID::Tiny kommt jetzt aus dev-perl/UUID-Tiny
#   perl-recent (CPAN/XML/Simple.pm) - XML::Simple kommt jetzt aus dev-perl/XML-Simple
PATCHES=(
	"${FILESDIR}/LMS-9.2.0_improved_softlink_target_check.patch"
	"${FILESDIR}/LMS-9.2.0_move_client_playlist_path.patch"
	"${FILESDIR}/LMS-9.2.0_enable_Proxy_Support_for_HTTPS_Connections.patch"
	"${FILESDIR}/LMS-9.2.0_optimized_SSL_and_Internet_access_Info_part_1.patch"
	"${FILESDIR}/LMS-9.2.0_optimized_SSL_and_Internet_access_Info_part_2.patch"
	"${FILESDIR}/LMS-9.2.0_optimized_SSL_and_Internet_access_Info_part_3.patch"
	"${FILESDIR}/LMS-9.2.0_optimized_SSL_and_Internet_access_Info_part_4.patch"
	"${FILESDIR}/LMS-9.2.0_optimized_SSL_and_Internet_access_Info_part_5.patch"
	"${FILESDIR}/LMS-9.2.0_server_address_detection_without_default_route.patch"
	"${FILESDIR}/LMS-9.2.0_hide_music_by_genre.patch"
)

# Diese Dateien aus lib/ bleiben erhalten. Es sind LMS-eigene Module oder von LMS
# veraenderte Kopien, die es so nicht als Gentoo-Paket gibt:
#   Async/Util.pm               - wird von LMS selbst gepflegt
#   AnyEvent/Impl/PerfMonEV.pm  - LMS-eigen, fuer --perfmon
#   MPEG/Audio/Frame.pm         - LMS-Erweiterung read_ref (Slim/Player/SB1SliMP3Sync.pm)
#   DBIx/Migration.pm           - Spalte "name" statt "key", Parameter dbh (Slim/Schema.pm)
#   Protocol/WebSocket/Frame.pm - LMS-Patch fuer Ping/Pong, passt zu Protocol-WebSocket 0.26
# Alle anderen Dateien in lib/ sind Fixes fuer alte Modulversionen bzw. Windows
# und entfallen. lib/ steht in Slim/bootstrap.pm im @INC vor den System-Modulen.
LMS_LIB_KEEP=(
	"Async/Util.pm"
	"AnyEvent/Impl/PerfMonEV.pm"
	"MPEG/Audio/Frame.pm"
	"DBIx/Migration.pm"
	"Protocol/WebSocket/Frame.pm"
)

src_prepare() {
	elog "MY_PF=${MY_PF}"
	elog "S=${S}"

	default

	# Der Benutzer wird von /etc/init.d/${MY_PN} per "start-stop-daemon --user" gesetzt.

	# Wie der upstream "noCPAN"-Tarball: keine mitgelieferten Perl-Module (LMS #1640).
	elog "Removing bundled CPAN modules, system modules from dev-perl/* are used"
	rm -r CPAN || die

	# lib/: nur die LMS-eigenen bzw. veraenderten Module behalten
	elog "Keeping LMS specific modules in lib/: ${LMS_LIB_KEEP[*]}"
	mv lib "${T}/lib.orig" || die
	local f
	for f in "${LMS_LIB_KEEP[@]}"; do
		[[ -f ${T}/lib.orig/${f} ]] || die "lib/${f} fehlt im Snapshot - LMS_LIB_KEEP pruefen"
		mkdir -p "lib/${f%/*}" || die
		cp "${T}/lib.orig/${f}" "lib/${f}" || die
	done

	# Was upstream nicht in den Linux-Release-Tarball packt (ermittelt durch Vergleich
	# von lyrionmusicserver-9.1.1-noCPAN.tgz mit dem Git-Tag 9.1.1):
	#   Bin/ (vorkompilierte flac/sox/lame usw., wir nutzen die Gentoo-Pakete),
	#   Firmware/ (laedt LMS bei Bedarf selbst), Tests, Git-/Editor-Dateien,
	#   das macOS/Windows-Plugin PreventStandby und die ExtJS-Debug-Version
	elog "Removing files that are not part of the upstream release tarball"
	rm -rf Bin Firmware t .github .editorconfig .gitignore \
		Slim/Plugin/PreventStandby Slim/Plugin/UPnP/t \
		HTML/EN/html/ext/ext-all-debug.js || die

	# revision.txt wird upstream beim Release-Build erzeugt (Revision und Build-Datum,
	# angezeigt u.a. auf der Statusseite)
	printf '%s\n%s\n' "${LMS_REVISION}" "${LMS_BUILDDATE}" > revision.txt || die
}

src_install() {
	# Everything in our package into the /opt hierarchy
	elog "Installing package files"
	dodir "${BINDIR}"
	cp -aR ${S}/* "${ED}/${BINDIR}" || die "Unable to install package files"
	rm ${ED}/${BINDIR}/{Changelog*,License*,README.md,SOCKS.txt}

	# The custom OS module for Gentoo - provides OS-specific path details
	elog "Import custom paths to match Gentoo specifications"
	cp "${FILESDIR}/gentoo-filepaths.pm" "${ED}/${BINDIR}/Slim/Utils/OS/Custom.pm" || die "Unable to install Gentoo custom OS module"
	fperms 644 "${BINDIR}/Slim/Utils/OS/Custom.pm"

	# Install my own convert.conf file instead of the default one
	elog "In den nachfolgenden Schritten wird eine eigene convert.conf Datei installiert"
	elog "Bennene die Datei ${ED}${BINDIR}/convert.conf in ${ED}${BINDIR}/convert.conf.orig um"
	mv "${ED}${BINDIR}/convert.conf" "${ED}${BINDIR}/convert.conf.orig"
	elog "Ich fuege nun meine eigene convert.conf Datei hinzu"
	elog "Kopiere die Datei ${FILESDIR}/${MY_PF}.convert.conf nach ${ED}${BINDIR}/convert.conf"
	cp -a "${FILESDIR}/${MY_PF}.convert.conf" "${ED}${BINDIR}/convert.conf" || die "Eigene convert.conf ${FILESDIR}/${MY_PF}.convert.conf fehlt"

	# Documentation
	dodoc Changelog*.html
	dodoc License*.txt
	dodoc "${FILESDIR}/Gentoo-plugins-README.txt"

	# This may seem a weird construct, but it saves me from receiving QA messages on OpenRC systems
	if use systemd ; then
		# Install unit file (systemd)
		cat "${FILESDIR}/${MY_PN}.service" | sed "s/^#Env/Env/" > "${S}/../${MY_PN}.service"
		systemd_dounit "${S}/../${MY_PN}.service"
	else
		# Install init script (OpenRC)
		newinitd "${FILESDIR}/${MY_PN}.init.d" "${MY_PN}"
	fi
	newconfd "${FILESDIR}/${MY_PN}.conf.d" "${MY_PN}"

	# prepare data and log file locations
	elog "Set up log and data file locations"
	for TARGETDIR in ${LOGDIR} ${DATADIR} ${PREFSDIR} ${CACHEDIR} ${USRPLUGINSDIR} ${CLIENTPLAYLISTSDIR}; do
		keepdir ${TARGETDIR}
		fowners ${RUN_UID}:${RUN_GID} "${TARGETDIR}"
		fperms 770 "${TARGETDIR}"
	done
	for LOGFILE in server scanner perfmon; do
		touch "${ED}/${LOGDIR}/${LOGFILE}.log"
		fowners ${RUN_UID}:${RUN_GID} "${LOGDIR}/${LOGFILE}.log"
	done

	# Install logrotate support
	insinto /etc/logrotate.d
	newins "${FILESDIR}/${MY_PN}.logrotate.d" "${MY_PN}"
}

lms_starting_instr() {
	elog "Lyrion Music Server can be started with the following command:"
	if use systemd ; then
		elog "\tsystemctl start ${MY_PN}"
	else
		elog "\t/etc/init.d/${MY_PN} start"
	fi
	elog ""
	elog "Lyrion Music Server can be automatically started on each boot"
	elog "with the following command:"
	if use systemd ; then
		elog "\tsystemctl enable ${MY_PN}"
	else
		elog "\trc-update add ${MY_PN} default"
	fi
	elog ""
	elog "You might want to examine and modify the following configuration"
	elog "file before starting Lyrion Music Server:"
	elog "\t/etc/conf.d/${MY_PN}"
	elog ""

	# Discover the port number from the preferences, but if it isn't there
	# then report the standard one.
	httpport=$(gawk '$1 == "httpport:" { print $2 }' "${ROOT}${SVRPREFS}" 2>/dev/null)
	elog "You may access and configure the Lyrion Music Server by browsing to:"
	elog "\thttp://localhost:${httpport:-9000}/"
	elog ""
}

pkg_postinst() {

	# Point user to database configuration step, if an old installation
	# of SBS is found.
	if [ -f "${SBS_SVRPREFS}" ]; then
		elog "If this is a new installation of the Lyrion Music Server and you"
		elog "previously used Squeezebox Server (media-sound/squeezeboxserver)"
		elog "then you may migrate your previous preferences and plugins by"
		elog "running the following command (note that this will overwrite any"
		elog "current preferences and plugins):"
		elog "\temerge --config =${CATEGORY}/${PF}"
		elog ""
	fi

	# Tell user where they should put any manually-installed plugins.
	elog "Manually installed plugins should be placed in the following"
	elog "directory:"
	elog "\t${USRPLUGINSDIR}"
	elog ""

	# Bug: LMS should not write to /etc
	# Move existing preferences from /etc to /var/lib
	if [ ! -f "${PREFSDIR}/server.prefs" ]; then
		if [ -d "${R1_PREFSDIR}" ]; then
			cp -r "${R1_PREFSDIR}"/* "${PREFSDIR}" || die "Failed to copy preferences"
			rm -r "${R1_PREFSDIR}"
			chown -R ${RUN_UID}:${RUN_GID} "${PREFSDIR}"
		fi
	fi

	# Show some instructions on starting and accessing the server.
	lms_starting_instr
}

lms_remove_db_prefs() {
	MY_PREFS=$1

	einfo "Correcting database connection configuration:"
	einfo "\t${MY_PREFS}"
	TMPPREFS="${T}"/lmsserver-prefs-$$
	touch "${EROOT}${MY_PREFS}"
	sed -e '/^dbusername:/d' -e '/^dbpassword:/d' -e '/^dbsource:/d' < "${EROOT}${MY_PREFS}" > "${TMPPREFS}"
	mv "${TMPPREFS}" "${EROOT}${MY_PREFS}"
	chown ${RUN_UID}:${RUN_GID} "${EROOT}${MY_PREFS}"
	chmod 660 "${EROOT}${MY_PREFS}"
}

lms_clean_oldfiles() {
	einfo "locating "
	MY_PERL_VENDORPATH=$(LANG="en_US.UTF-8" LC_ALL="en_US.UTF-8" perl -V | grep vendorarch | sed "s/^.*vendorarch=//" | sed "s/ .*$//g")
	cd ${MY_PERL_VENDORPATH}
	find -type f | sed "s/^\.\///" | grep -v "/DBIx/" | while read file; do 
		if [ -f ${EROOT}${BINDIR}/CPAN/${file} ]; then
			rm -v ${EROOT}${BINDIR}/CPAN/${file}
		fi
	done
	cd - &>/dev/null

	# delete empty directories in LMS path
	cd ${EROOT}${BINDIR}
	MY_SEARCHDEPTH=5
	while [  ${MY_SEARCHDEPTH} -gt 0 ]; do
		find -mindepth ${MY_SEARCHDEPTH} -maxdepth ${MY_SEARCHDEPTH} -type d -empty -exec rmdir -v {} \;
		MY_SEARCHDEPTH=$((MY_SEARCHDEPTH-1))
	done
	cd - &>/dev/null
}

pkg_config() {
	einfo "Press ENTER to migrate any preferences from a previous installation of"
	einfo "Squeezebox Server (media-sound/squeezeboxserver) to this installation"
	einfo "of Lyrion Music Server."
	einfo ""
	einfo "Note that this will remove any current preferences and plugins and"
	einfo "therefore you should take a backup if you wish to preseve any files"
	einfo "from this current Lyrion Music Server installation."
	einfo ""
	einfo "Alternatively, press Control-C to abort now..."
	read

	# Preferences.
	einfo "Migrating previous Squeezebox Server configuration:"
	if [ -f "${SBS_SVRPREFS}" ]; then
		[ -d "${EROOT}${PREFSDIR}" ] && rm -rf "${EROOT}${PREFSDIR}"
		einfo "\tPreferences (${SBS_PREFSDIR})"
		cp -r "${EROOT}${SBS_PREFSDIR}" "${EROOT}${PREFSDIR}"
		chown -R ${RUN_UID}:${RUN_GID} "${EROOT}${PREFSDIR}"
		chmod -R u+w,g+w "${EROOT}${PREFSDIR}"
		chmod 770 "${EROOT}${PREFSDIR}"
	fi

	# Plugins installed through the built-in extension manager.
	if [ -d "${EROOT}${SBS_SVRPLUGINSDIR}" ]; then
		einfo "\tServer plugins (${SBS_SVRPLUGINSDIR})"
		[ -d "${EROOT}${SVRPLUGINSDIR}" ] && rm -rf "${EROOT}${SVRPLUGINSDIR}"
		cp -r "${EROOT}${SBS_SVRPLUGINSDIR}" "${EROOT}${SVRPLUGINSDIR}"
		chown -R ${RUN_UID}:${RUN_GID} "${EROOT}${SVRPLUGINSDIR}"
		chmod -R u+w,g+w "${EROOT}${SVRPLUGINSDIR}"
		chmod 770 "${EROOT}${SVRPLUGINSDIR}"
	fi

	# Plugins manually installed by the user.
	if [ -d "${EROOT}${SBS_USRPLUGINSDIR}" ]; then
		einfo "\tUser plugins (${SBS_USRPLUGINSDIR})"
		[ -d "${EROOT}${USRPLUGINSDIR}" ] && rm -rf "${EROOT}${USRPLUGINSDIR}"
		cp -r "${EROOT}${SBS_USRPLUGINSDIR}" "${EROOT}${USRPLUGINSDIR}"
		chown -R ${RUN_UID}:${RUN_GID} "${EROOT}${USRPLUGINSDIR}"
		chmod -R u+w,g+w "${EROOT}${USRPLUGINSDIR}"
		chmod 770 "${EROOT}${USRPLUGINSDIR}"
	fi

	# Remove the existing MySQL preferences from Squeezebox Server (if any).
	lms_remove_db_prefs "${SVRPREFS}"

	# Scan system for possible version conflicts
	lms_clean_oldfiles

	# Phew - all done. Give some tips on what to do now.
	einfo "Done."
	einfo ""
}
