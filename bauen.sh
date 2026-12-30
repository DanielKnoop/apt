#!/bin/bash
# Pakete aus der Liste laden, prüfen und daraus den Index unter site/ bauen.
# Aufruf: bauen.sh [LISTE]
set -euo pipefail
cd "$(dirname "$0")"
liste=${1:-pakete.txt}
test ! -e site
archs="armhf arm64"
mkdir -p site/pool/main
while read -r summe url; do
    [[ -n $summe && $summe != \#* ]] || continue
    [[ $summe =~ ^[0-9a-f]{64}$ ]]
    datei=$(mktemp)
    curl -fsSL --retry 3 "$url" -o "$datei"
    echo "$summe  $datei" | sha256sum -c --quiet -
    paket=$(dpkg-deb -f "$datei" Package)
    version=$(dpkg-deb -f "$datei" Version)
    arch=$(dpkg-deb -f "$datei" Architecture)
    [[ " all $archs " == *" $arch "* ]]
    ziel=site/pool/main/${paket}_${version#*:}_${arch}.deb
    test ! -e "$ziel"
    install -m644 "$datei" "$ziel"
    rm "$datei"
    echo "$paket $version $arch"
done <"$liste"
for arch in $archs; do
    index=dists/trixie/main/binary-$arch
    mkdir -p "site/$index"
    # Enthält auch die Pakete mit Architektur all.
    (cd site && apt-ftparchive --arch "$arch" packages pool >"$index/Packages")
    grep -q '^Package: ' "site/$index/Packages"
    gzip -n -9k "site/$index/Packages"
done
o=APT::FTPArchive::Release
(cd site && apt-ftparchive -o $o::Origin=DanielKnoop -o $o::Label=DanielKnoop -o $o::Suite=trixie \
    -o $o::Codename=trixie -o $o::Architectures="$archs" -o $o::Components=main release dists/trixie) >Release
mv Release site/dists/trixie/
cp danielknoop.gpg danielknoop.sources site/
{
    cat index.html
    awk '/^Package:/{p=$2} /^Architecture:/{a=$2} /^Version:/{v=$2} /^$/{print "<li><code>" p "</code> " v " (" a ")</li>"}' \
        site/dists/trixie/main/binary-*/Packages | sort -u
    echo '</ul>'
} >site/index.html
