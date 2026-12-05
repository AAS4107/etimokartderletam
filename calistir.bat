@echo off
chcp 65001 >nul
cd /d "%~dp0"
set PY=
where py >nul 2>nul && set PY=py -3
if not defined PY (where python >nul 2>nul && set PY=python)
if not defined PY (
  echo [HATA] Python bulunamadi. Windows 10/11: python.org'dan 3.12, Windows 7/8: python.org'dan 3.8.10 yukle.
  pause & exit /b 1
)
%PY% etimokart.py
if errorlevel 1 pause
