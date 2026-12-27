@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title Etimokart - EXE derleyici

echo ==== Etimokart EXE derleyici ====
echo.

rem --- Python'u bul ---
set PY=
where py >nul 2>nul && set PY=py -3
if not defined PY (where python >nul 2>nul && set PY=python)
if not defined PY (
  echo [HATA] Python bulunamadi. https://www.python.org/downloads/ adresinden yukle.
  echo Kurulumda "Add python.exe to PATH" kutusunu isaretle, sonra bu dosyayi tekrar calistir.
  pause
  exit /b 1
)

rem --- Gerekli dosyalar var mi ---
for %%F in (etimokart.py api.py hata_kaydi.py bildirim.py logo.ico) do (
  if not exist "%%F" (
    echo [HATA] %%F bu klasorde yok. derle.bat ile ayni klasore koy.
    pause
    exit /b 1
  )
)

echo [1/3] PyInstaller ve certifi kuruluyor...
%PY% -m pip install --upgrade pip pyinstaller certifi
if errorlevel 1 (
  echo [HATA] Paketler kurulamadi. Internet baglantini kontrol et.
  pause
  exit /b 1
)

echo.
echo [2/3] EXE derleniyor (1-3 dakika surebilir)...
%PY% -m PyInstaller --noconfirm --clean --onefile --windowed ^
  --name Etimokart --icon logo.ico ^
  --add-data "logo.ico;." ^
  --hidden-import api --hidden-import hata_kaydi --hidden-import bildirim ^
  --collect-data certifi ^
  etimokart.py
if errorlevel 1 (
  echo [HATA] Derleme basarisiz. Yukaridaki hata mesajini kopyalayip gonder.
  pause
  exit /b 1
)

echo.
echo [3/3] Temizlik...
rmdir /s /q build 2>nul
del /q Etimokart.spec 2>nul

echo.
echo ==== TAMAM ====
echo EXE dosyasi: %~dp0dist\Etimokart.exe
echo Bu tek dosyayi istedigin bilgisayara kopyalayabilirsin (Python gerekmez).
explorer "%~dp0dist"
pause
