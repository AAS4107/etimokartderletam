#!/bin/sh
# Etimokart - kaynak koddan calistir. Linux (Fedora, Pardus, Debian, Ubuntu...), Raspberry Pi,
# macOS, BSD ve Solaris/illumos icin. Derleme gerekmez, sadece Python 3 + tkinter yeterli.
cd "$(dirname "$0")" || exit 1

PY=""
for c in python3 python3.12 python3.11 python3.10 python3.9 python3.8 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0]==3 else 1)' 2>/dev/null; then
    PY="$c"; break
  fi
done
if [ -z "$PY" ]; then
  echo "[HATA] Python 3 bulunamadi."
  echo "  Debian/Ubuntu/Pardus/Raspberry Pi : sudo apt install python3 python3-tk"
  echo "  Fedora                            : sudo dnf install python3 python3-tkinter"
  echo "  Solaris 11 / OpenIndiana          : sudo pkg install python-39 tkinter-39   (surum adi sistemine gore degisir)"
  echo "  macOS                             : https://www.python.org/downloads/macos/"
  exit 1
fi

if ! "$PY" -c "import tkinter" 2>/dev/null; then
  echo "[HATA] Python'da tkinter yok. Su komutlardan sistemine uygun olani calistir:"
  echo "  Debian/Ubuntu/Pardus/Raspberry Pi : sudo apt install python3-tk"
  echo "  Fedora                            : sudo dnf install python3-tkinter"
  echo "  Arch                              : sudo pacman -S tk"
  echo "  Solaris 11 / OpenIndiana          : sudo pkg install tkinter-39   (surum adi sistemine gore degisir)"
  echo "  macOS (Homebrew)                  : brew install python-tk"
  exit 1
fi

exec "$PY" etimokart.py "$@"
