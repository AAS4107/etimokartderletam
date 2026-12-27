#!/bin/bash
# Etimokart - Linux / Raspberry Pi icin tek dosyalik calistirilabilir dosya derler.
# Fedora, Pardus, Debian, Ubuntu, Raspberry Pi OS. Cikti: dist/Etimokart
# (Derlenen dosya, derlendigi islemci turunde calisir: PC icin x86_64, Pi icin arm.)
cd "$(dirname "$0")" || exit 1
set -e
echo "==== Etimokart Linux derleyici ===="
command -v python3 >/dev/null || { echo "[HATA] python3 yok. Once ./calistir.sh calistirip yonergeleri oku."; exit 1; }
python3 -c "import tkinter" 2>/dev/null || { echo "[HATA] tkinter yok. ./calistir.sh yonergeleri gosterir."; exit 1; }
python3 -c "import venv" 2>/dev/null || { echo "[HATA] venv yok. Debian/Ubuntu/Pi: sudo apt install python3-venv"; exit 1; }
for f in etimokart.py api.py hata_kaydi.py bildirim.py logo.ico; do [ -f "$f" ] || { echo "[HATA] $f yok."; exit 1; }; done

python3 -m venv .derle_venv
. .derle_venv/bin/activate
python -m pip install --upgrade pip pyinstaller certifi
python -m PyInstaller --noconfirm --clean --onefile --name Etimokart \
  --add-data "logo.ico:." --hidden-import api --hidden-import hata_kaydi --hidden-import bildirim \
  --collect-data certifi etimokart.py
deactivate
rm -rf build .derle_venv Etimokart.spec
echo
echo "==== TAMAM ==== -> $(pwd)/dist/Etimokart"
