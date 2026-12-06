#!/bin/bash
# Debian 11 konteynerinde calisir. Eski glibc ile derlendigi icin sonuc:
# Debian 11+, Ubuntu 20.04+, Pardus 21+, Fedora 33+ ve Raspberry Pi OS uzerinde calisir.
# Kullanim: bash paketleme/linux_paketle.sh <amd64|arm64|armhf> <surum>
set -euo pipefail
ARCH="${1:?mimari gerekli: amd64 | arm64 | armhf}"
VER="${2:-1.0}"
cd "$(dirname "$0")/.."
export DEBIAN_FRONTEND=noninteractive

# Debian 11 destek suresi doldu: depo archive.debian.org'a tasinmis olabilir.
if ! apt-get update -qq; then
  echo "Normal depo ulasilamadi; archive.debian.org kullaniliyor."
  sed -i -e 's|deb.debian.org/debian-security|archive.debian.org/debian-security|g' \
         -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
         -e '/bullseye-updates/d' /etc/apt/sources.list
  echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive
  apt-get update -qq
fi
apt-get install -y -qq --no-install-recommends python3 python3-pip python3-venv python3-tk tk-dev \
  binutils build-essential zlib1g-dev rpm ca-certificates file
python3 -m venv /tmp/venv
set +u; . /tmp/venv/bin/activate; set -u
python -m pip install --upgrade pip pyinstaller certifi

rm -rf build dist cikti; mkdir -p cikti
python -m PyInstaller --noconfirm --clean --onefile --name etimokart \
  --add-data "logo.ico:." --hidden-import api --hidden-import hata_kaydi \
  --collect-data certifi etimokart.py
test -x dist/etimokart
file dist/etimokart

. paketleme/paketle_fonksiyonlari.sh
case "$ARCH" in
  amd64)
    deb_yap "$VER" amd64 "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb"
    cp "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb" "cikti/Etimokart-$VER-Pardus-amd64.deb"
    cp "cikti/Etimokart-$VER-Debian-Ubuntu-amd64.deb" "cikti/Etimokart-$VER-Chromebook-amd64.deb"
    rpm_yap "$VER" x86_64 "cikti/Etimokart-$VER-Fedora-x86_64.rpm" || echo "::warning::rpm uretilemedi (deb dosyalari etkilenmedi)"
    ;;
  arm64)
    deb_yap "$VER" arm64 "cikti/Etimokart-$VER-RaspberryPi-arm64.deb"
    cp "cikti/Etimokart-$VER-RaspberryPi-arm64.deb" "cikti/Etimokart-$VER-Debian-Ubuntu-arm64.deb"
    cp "cikti/Etimokart-$VER-RaspberryPi-arm64.deb" "cikti/Etimokart-$VER-Chromebook-ARM64.deb"
    rpm_yap "$VER" aarch64 "cikti/Etimokart-$VER-Fedora-aarch64.rpm" || echo "::warning::rpm uretilemedi (deb dosyalari etkilenmedi)"
    ;;
  armhf)
    deb_yap "$VER" armhf "cikti/Etimokart-$VER-RaspberryPi-armhf.deb"
    ;;
  *) echo "Bilinmeyen mimari: $ARCH"; exit 1 ;;
esac
ls -la cikti
