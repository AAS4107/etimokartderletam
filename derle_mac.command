#!/bin/bash
# Etimokart - macOS .app derleyici
cd "$(dirname "$0")" || exit 1
echo "==== Etimokart macOS derleyici ===="
echo

PY=$(command -v python3)
if [ -z "$PY" ]; then
  echo "[HATA] python3 bulunamadi. https://www.python.org/downloads/macos/ adresinden yukle,"
  echo "sonra bu dosyayi tekrar calistir."
  read -r -p "Kapatmak icin Enter..."; exit 1
fi

# tkinter var mi? (Homebrew Python'da varsayilan olarak yoktur)
if ! "$PY" -c "import tkinter" 2>/dev/null; then
  echo "[HATA] Bu Python'da tkinter yok."
  echo "Cozum: python.org'dan Python yukle (tkinter dahildir)"
  echo "veya Homebrew kullaniyorsan: brew install python-tk"
  read -r -p "Kapatmak icin Enter..."; exit 1
fi

for f in etimokart.py api.py hata_kaydi.py bildirim.py logo.ico; do
  if [ ! -f "$f" ]; then
    echo "[HATA] $f bu klasorde yok. derle_mac.command ile ayni klasore koy."
    read -r -p "Kapatmak icin Enter..."; exit 1
  fi
done

echo "[1/3] Sanal ortam ve paketler kuruluyor..."
"$PY" -m venv .derle_venv || { echo "[HATA] venv olusturulamadi."; read -r -p "Enter..."; exit 1; }
# shellcheck disable=SC1091
source .derle_venv/bin/activate
python -m pip install --upgrade pip pyinstaller certifi pillow || { echo "[HATA] Paketler kurulamadi. Interneti kontrol et."; read -r -p "Enter..."; exit 1; }

echo
echo "[2/3] .app derleniyor (1-3 dakika surebilir)..."
python -m PyInstaller --noconfirm --clean --windowed --onedir \
  --name Etimokart --icon logo.ico \
  --osx-bundle-identifier com.etimokart.app \
  --add-data "logo.ico:." \
  --hidden-import api --hidden-import hata_kaydi --hidden-import bildirim \
  --collect-data certifi \
  etimokart.py
if [ $? -ne 0 ]; then
  echo "[HATA] Derleme basarisiz. Yukaridaki hata mesajini kopyalayip gonder."
  read -r -p "Kapatmak icin Enter..."; exit 1
fi

echo
echo "[3/3] Temizlik ve zip..."
deactivate
rm -rf build .derle_venv Etimokart.spec
rm -rf dist/Etimokart   # onedir klasoru, .app yeterli
(cd dist && ditto -c -k --keepParent Etimokart.app Etimokart-mac.zip)

echo
echo "==== TAMAM ===="
echo "Uygulama: $(pwd)/dist/Etimokart.app"
echo "Paylasmak icin: $(pwd)/dist/Etimokart-mac.zip"
open dist
read -r -p "Kapatmak icin Enter..."
