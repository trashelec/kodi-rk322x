#!/bin/sh
# Debian's ffmpeg source ($FFVER), unmodified, then patches/*.patch (see each header)
set -e
printf 'Types: deb-src\nURIs: http://deb.debian.org/debian\nSuites: trixie trixie-updates\nComponents: main\n\nTypes: deb-src\nURIs: http://deb.debian.org/debian-security\nSuites: trixie-security\nComponents: main\n' > /etc/apt/sources.list.d/src.sources
apt-get update
mkdir -p src && cd src
apt-get source --download-only ffmpeg=$FFVER
dpkg-source -x ffmpeg_${FFVER#*:}.dsc ff
for p in "$GITHUB_WORKSPACE"/patches/*.patch; do echo "patch $p"; patch -p1 -d ff < "$p"; done
