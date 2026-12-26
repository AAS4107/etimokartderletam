#!/bin/bash
# Ubuntu 22.04 konteynerinde calisir (glibc 2.35). Sonuc su sistemlerde calisir:
# Ubuntu 22.04+, Debian 12+, Pardus 23+, Fedora 36+, Raspberry Pi OS (Bookworm) ve sonrasi.
# Kullanim: bash paketleme/linux_paketle.sh <amd64|arm64|armhf> <surum>
set -euo pipefail
ARCH="${1:?mimari gerekli: amd64 | arm64 | armhf}"
VER="${2:-5.0}"
cd "$(dirname "$0")/.."
export DEBIAN_FRONTEND=noninteractive

printf 'Acquire::Retries "5";\n' > /etc/apt/apt.conf.d/99retries
apt-get update -qq
apt-get install -y -qq --no-install-recommends python3 python3-pip python3-venv python3-tk tk-dev libpython3-dev \
  binutils build-essential zlib1g-dev rpm ca-certificates file
python3 -m venv /tmp/venv
set +u; . /tmp/venv/bin/activate; set -u
python -m pip install --upgrade pip pyinstaller certifi

rm -rf build dist cikti; mkdir -p cikti
python -m PyInstaller --noconfirm --clean --onefile --name etimokart \
  --add-data "logo.ico:." --hidden-import api --hidden-import hata_kaydi --hidden-import bildirim \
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
