#!/bin/bash
# Index mit dem Schlüssel aus APT_SIGNING_KEY signieren und gegen die
# veröffentlichte Schlüsseldatei prüfen.
set -euo pipefail
cd "$(dirname "$0")"
GNUPGHOME=$(mktemp -d)
export GNUPGHOME
trap 'gpgconf --kill all; rm -rf "$GNUPGHOME"' EXIT
gpg --batch --quiet --import <<<"$APT_SIGNING_KEY"
unset APT_SIGNING_KEY
schluessel=$PWD/danielknoop.gpg
cd site/dists/trixie
gpg --batch --digest-algo SHA256 --clearsign -o InRelease Release
gpg --batch --digest-algo SHA256 -ab -o Release.gpg Release
gpgv --keyring "$schluessel" InRelease
gpgv --keyring "$schluessel" Release.gpg Release
