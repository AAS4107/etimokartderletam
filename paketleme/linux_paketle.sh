#!/bin/bash
set -euo pipefail
VER="${1:?surum gerekli}"
ADRES="${2:-https://api.etimokart.com.tr}"
cd "$(dirname "$0")/.."
rm -rf dist cikti; mkdir -p dist cikti
. paketleme/paketle_fonksiyonlari.sh

derle() {
  "$1" -std=c++17 -Os -s -static -Wall -Wextra -Werror -DADRES="\"$ADRES\"" masaustu/etimokart.cpp -o dist/etimokart
}

derle g++
./dist/etimokart --dene
deb_yap "$VER" amd64 "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb"
cp "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb" "cikti/Etimokart-$VER-Pardus-amd64.deb"
cp "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb" "cikti/Etimokart-$VER-Chromebook-amd64.deb"
rpm_yap "$VER" x86_64 "cikti/Etimokart-$VER-Fedora-x86_64.rpm"

derle aarch64-linux-gnu-g++
deb_yap "$VER" arm64 "cikti/Etimokart-$VER-RaspberryPi-arm64.deb"
cp "cikti/Etimokart-$VER-RaspberryPi-arm64.deb" "cikti/Etimokart-$VER-Debian-Ubuntu-arm64.deb"
cp "cikti/Etimokart-$VER-RaspberryPi-arm64.deb" "cikti/Etimokart-$VER-Chromebook-ARM64.deb"
rpm_yap "$VER" aarch64 "cikti/Etimokart-$VER-Fedora-aarch64.rpm"

derle arm-linux-gnueabihf-g++
deb_yap "$VER" armhf "cikti/Etimokart-$VER-RaspberryPi-armhf.deb"
ls -l cikti
