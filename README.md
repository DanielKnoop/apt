# APT-Pakete

Signierte Paketquelle für eigene Projekte, für Raspberry Pi OS 13
(Trixie) mit 32 Bit (armhf) und 64 Bit (arm64). Die Pakete werden in ihren Projekten gebaut und dort als
Release veröffentlicht. Hier stehen nur Liste, Index und Signatur.

| Paket | Geeignet für | Projekt |
|---|---|---|
| `ttyebus-dkms` | Zero W mit rpi-v6-Kernel | [ttyebus](https://github.com/DanielKnoop/ttyebus) |
| `ttyebus-gpio-dkms` | Vorabversion, Zero 2 W mit Kernel 6.18.65+rpt-rpi-v7, Zero W mit 6.18.65+rpt-rpi-v6 (0.5 dort nicht erprobt) | [ttyebus](https://github.com/DanielKnoop/ttyebus/tree/dev/gpio-telegramm/gpio) |
| `ebusd-weishaupt` | Vorabversion, 32 Bit ab ARMv6 und 64 Bit | [ebusd](https://github.com/DanielKnoop/ebusd/tree/dev/ttyebus-gpio-telegramm) |

## Einrichten

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://danielknoop.github.io/apt/danielknoop.gpg -o /etc/apt/keyrings/danielknoop.gpg
sudo curl -fsSL https://danielknoop.github.io/apt/danielknoop.sources -o /etc/apt/sources.list.d/danielknoop.sources
sudo apt update
```

Fingerabdruck des Schlüssels: `C30A 944C A20F 3B39 547E C0C3 DB7B 5C74 7941 B454`

## Paket aufnehmen

1. Paket im eigenen Projekt bauen und als Release veröffentlichen.
2. Prüfsumme und Adresse in `pakete.txt` eintragen.
3. Nach dem Push auf `main` baut und signiert der Workflow den Index.

`bauen.sh` bricht bei falscher Prüfsumme, doppelter Version oder fremder
Architektur ab. Der Schlüssel liegt als `APT_SIGNING_KEY` in der Umgebung
`apt-signing` und ist nur für `main` freigegeben.
