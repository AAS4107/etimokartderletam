#!/bin/bash
# Etimokart paketleme fonksiyonlari (deb + rpm). linux_paketle.sh tarafindan "source" edilir.
# Beklenen: depo kokunde dist/etimokart (derlenmis dosya), icon.png, paketleme/etimokart.desktop
MAINT="${ETIMOKART_MAINTAINER:-Etimokart <noreply@etimokart.com.tr>}"

kok_dosyalari_hazirla() {   # $1 = hedef kok dizin
  local P="$1"
  rm -rf "$P"
  install -Dm755 dist/etimokart "$P/opt/etimokart/etimokart"
  install -d "$P/usr/bin"
  ln -s /opt/etimokart/etimokart "$P/usr/bin/etimokart"
  install -Dm644 paketleme/etimokart.desktop "$P/usr/share/applications/etimokart.desktop"
  install -Dm644 icon.png "$P/usr/share/icons/hicolor/512x512/apps/etimokart.png"
}

deb_yap() {   # $1 = surum  $2 = mimari (amd64|arm64|armhf)  $3 = cikti dosyasi
  local VER="$1" ARCH="$2" OUT="$3" P
  P="$(mktemp -d)/pkg"
  kok_dosyalari_hazirla "$P"
  install -d "$P/DEBIAN"
  local SIZE
  SIZE=$(du -sk "$P" | cut -f1)
  cat > "$P/DEBIAN/control" <<CTL
Package: etimokart
Version: ${VER}
Section: games
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${SIZE}
Depends: xdg-utils
Recommends: chromium | chromium-browser | firefox-esr | firefox
Maintainer: ${MAINT}
Description: Etimokart - Turkce etimoloji oyunu
 Turkce kelimelerin kokenini tahmin ettiginiz cevrimici kelime oyunu.
 Puanlar ve arkadaslarla kapisma sunucuda tutulur.
CTL
  mkdir -p "$(dirname "$OUT")"
  dpkg-deb --root-owner-group -Zxz --build "$P" "$OUT" >/dev/null
  echo "deb hazir: $OUT"
}

rpm_yap() {   # $1 = surum  $2 = rpm mimarisi (x86_64|aarch64)  $3 = cikti dosyasi
  local VER="$1" RARCH="$2" OUT="$3" TOP
  TOP="$(mktemp -d)"
  mkdir -p "$TOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
  cat > "$TOP/SPECS/etimokart.spec" <<'SPEC'
%global debug_package %{nil}
%global __strip /bin/true
%global _build_id_links none
%global __os_install_post %{nil}
AutoReqProv: no
Name: etimokart
Version: %{ver}
Release: 1
Summary: Turkce etimoloji oyunu
License: Proprietary
URL: https://etimokart.com.tr
Requires: xdg-utils

%description
Turkce kelimelerin kokenini tahmin ettiginiz cevrimici kelime oyunu.
Puanlar ve arkadaslarla kapisma sunucuda tutulur.

%install
mkdir -p %{buildroot}/opt/etimokart %{buildroot}/usr/bin
mkdir -p %{buildroot}/usr/share/applications %{buildroot}/usr/share/icons/hicolor/512x512/apps
install -m 0755 %{srcdir}/dist/etimokart %{buildroot}/opt/etimokart/etimokart
ln -s /opt/etimokart/etimokart %{buildroot}/usr/bin/etimokart
install -m 0644 %{srcdir}/paketleme/etimokart.desktop %{buildroot}/usr/share/applications/etimokart.desktop
install -m 0644 %{srcdir}/icon.png %{buildroot}/usr/share/icons/hicolor/512x512/apps/etimokart.png

%files
/opt/etimokart/etimokart
/usr/bin/etimokart
/usr/share/applications/etimokart.desktop
/usr/share/icons/hicolor/512x512/apps/etimokart.png
SPEC
  rpmbuild -bb --target "$RARCH" \
    --define "_topdir $TOP" --define "ver $VER" --define "srcdir $PWD" \
    "$TOP/SPECS/etimokart.spec" >/dev/null
  mkdir -p "$(dirname "$OUT")"
  cp "$TOP"/RPMS/*/etimokart-*.rpm "$OUT"
  echo "rpm hazir: $OUT"
}
