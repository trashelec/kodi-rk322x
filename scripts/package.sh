#!/bin/sh
# package.sh PKG VERSION ARCH TRIPLET DRIVERSPKG APPLIANCE DESCRIPTION [EXTRA_LIBS...]
# Debian's libavcodec (rebuilt here) under Debian's real file name, diverted;
# Kodi defaults (appliance.xml); Estuary Home.xml without the from-Debian logo.
set -e
PKG=$1 VER=$2 ARCH=$3 T=$4 DRV=$5 APP=$6 DESC=$7
shift 7
L=usr/lib/$T
P=pkgroot
STRIP=strip
command -v $T-strip >/dev/null && STRIP=$T-strip
mkdir -p $P/DEBIAN $P/$L
# same file name as Debian's real file (the build tree only has .so.61;
# the full name is made at install time from the library version)
V=src/ff/libavcodec/version
REAL=libavcodec.so.$(awk '/define LIBAVCODEC_VERSION_MAJOR/{print $3}' ${V}_major.h).$(awk '/define LIBAVCODEC_VERSION_MINOR/{print $3}' $V.h).$(awk '/define LIBAVCODEC_VERSION_MICRO/{print $3}' $V.h)
echo "libavcodec real file: $REAL"
case "$REAL" in libavcodec.so.61.*.*) ;; *) echo "unexpected name"; exit 1;; esac
cp -L src/ff/libavcodec/libavcodec.so.61 $P/$L/$REAL
for x in "$@"; do cp -a "$x" $P/$L/; done
$STRIP --strip-unneeded $P/$L/$REAL
for x in $P/$L/librockchip_*.so.0; do [ -f "$x" ] && $STRIP --strip-unneeded "$x"; done
ls -la $P/$L
for s in preinst postinst postrm; do
	sed -e "s/@REAL@/$REAL/g" -e "s/@PKG@/$PKG/g" -e "s/@TRIPLET@/$T/g" pkg/$s > $P/DEBIAN/$s
	chmod 755 $P/DEBIAN/$s
done
install -D -m 0644 $APP $P/usr/share/kodi/system/settings/appliance.xml
cat > $P/DEBIAN/control <<EOF
Package: $PKG
Version: $VER
Architecture: $ARCH
Maintainer: tvbox-wrapfirst
Depends: kodi (= $KODIVER), libavcodec61 (= $FFVER), $DRV
Section: video
Priority: optional
Description: $DESC
 Debian's libavcodec 7.1.6, unmodified source plus the patches in patches/
 (hardware decoders that output DRM PRIME frames, used by Kodi's DRMPRIME
 decoder). Debian's libavcodec file is diverted, not replaced; removing this
 package gives it back. Also sets Kodi's defaults for the box (appliance.xml)
 and hides Estuary's from-Debian logo.
EOF
dpkg-deb --root-owner-group -b $P ${PKG}_${VER}_${ARCH}.deb
dpkg-deb -c ${PKG}_${VER}_${ARCH}.deb
