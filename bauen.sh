#!/bin/bash
# Pakete aus der Liste laden, prüfen und daraus den Index unter site/ bauen.
# Aufruf: bauen.sh [LISTE]
set -euo pipefail
cd "$(dirname "$0")"
liste=${1:-pakete.txt}
test ! -e site
index=site/dists/trixie/main/binary-armhf
mkdir -p site/pool/main "$index"
while read -r summe url; do
    [[ -n $summe && $summe != \#* ]] || continue
    [[ $summe =~ ^[0-9a-f]{64}$ ]]
    datei=$(mktemp)
    curl -fsSL --retry 3 "$url" -o "$datei"
    echo "$summe  $datei" | sha256sum -c --quiet -
    paket=$(dpkg-deb -f "$datei" Package)
    version=$(dpkg-deb -f "$datei" Version)
    arch=$(dpkg-deb -f "$datei" Architecture)
    [[ $arch == all || $arch == armhf ]]
    ziel=site/pool/main/${paket}_${version#*:}_${arch}.deb
    test ! -e "$ziel"
    install -m644 "$datei" "$ziel"
    rm "$datei"
    echo "$paket $version $arch"
done <"$liste"
(cd site && apt-ftparchive packages pool >"${index#site/}/Packages")
grep -q '^Package: ' "$index/Packages"
gzip -n -9k "$index/Packages"
o=APT::FTPArchive::Release
(cd site && apt-ftparchive -o $o::Origin=DanielKnoop -o $o::Label=DanielKnoop -o $o::Suite=trixie \
    -o $o::Codename=trixie -o $o::Architectures=armhf -o $o::Components=main release dists/trixie) >Release
mv Release site/dists/trixie/
cp danielknoop.gpg danielknoop.sources site/
{
    cat index.html
    awk '/^Package:/{p=$2} /^Version:/{print "<li><code>" p "</code> " $2 "</li>"}' "$index/Packages"
    echo '</ul>'
} >site/index.html
