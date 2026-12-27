# Etimokart - tum paket (derle + imzala)

Tek bir dosya (`.github/workflows/build.yml`) her seyi yapar: derler, imzalar, toplar.

## Ne uretir?
Windows (kurulum sihirbazi + tasinabilir exe, Win 10/11 ve Win 7/8) · macOS .dmg (Apple Silicon + Intel) ·
Debian/Ubuntu, Pardus, Chromebook ve Raspberry Pi icin .deb · Fedora icin .rpm · Android .apk ve .aab ·
SHA256SUMS.txt, GPG imzali SHA256SUMS.txt (imza dosyanin icinde), GPG acik anahtari ve TUBITAK belgeleri.
Hepsi `Etimokart-TUM-DOSYALAR` adli tek artifact'ta toplanir.

## GitHub'a yukleme
1. DEPOYU **OZEL (private)** YAP (anahtarlar icin gerekli).
2. Zip'i ac. `.github` HARIC her seyi yukle (paketleme, belgeler dahil).
3. Add file > Create new file: ad kutusuna `.github/workflows/build.yml`, icerik `workflow_build.yml` metni, Commit.

## 1) Imza anahtarlarini uret (bir kez)
Actions > "Etimokart derle ve imzala" > Run workflow > SADECE "anahtar_olustur" kutusunu isaretle (digerlerinin isaretini kaldir).
Artifacts > `ANAHTARLAR-GIZLI` indir:
- `BILGILER.txt` icindeki 7 degeri Settings > Secrets and variables > Actions > New repository secret ile ekle.
- `etimokart-android.keystore`, `etimokart-windows.pfx`, `etimokart-gpg-gizli.asc` dosyalarini GUVENLI YEDEKLE (kaybedersen ayni imzayla guncelleme yapamazsin). Sonra artifact'i sil.

## 2) Derle
Run workflow > surumu yaz, istediklerini sec (anahtar_olustur kapali). Bitince Artifacts > `Etimokart-TUM-DOSYALAR`.

## Hangi dosya nasil imzalanir?
| Dosya | Imza | Kaynagi |
|---|---|---|
| Windows exe / kurulum | Authenticode (signtool) | `WINDOWS_PFX_*` secret'lari. Varsayilan kendinden imzali sertifika; gercek sertifikan varsa ayni secret adlarina koy. |
| macOS .app / .dmg | Ad-hoc imza; Apple Developer ID secret'lari varsa gercek imza + noter onayi | `MACOS_CERT_P12_B64`, `MACOS_CERT_PASS`, `MACOS_IDENTITY`, `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` (istege bagli) |
| Android apk / aab | Kendi anahtarin (apksigner / jarsigner) | `ANDROID_*` secret'lari |
| deb, rpm, hepsi | rpm icine gomulu imza + imzali SHA256SUMS.txt (ayri .asc yok) | `GPG_PRIVATE_B64` |

Onemli: kendinden imzali Windows sertifikasi ve ad-hoc macOS imzasi SmartScreen / Gatekeeper uyarisini KALDIRMAZ.
Uyariyi kaldirmak icin ucretli sertifika gerekir (Windows kod imzalama sertifikasi; Apple Developer Program, yilda 99 dolar).

## AAB (Google Play)
Ayni `ANDROID_*` secret'lari kullanilir. "aab" kutusunu isaretle. Her Play guncellemesinde surumu artir.

## Klasorler
Logo: icon.png, icon_fg.png, icon_bg.png (Android ikonu), presplash.png (acilis ekrani), logo.png (giris ekrani). Daha net logo icin ayni adlarla yuksek cozunurluklu PNG yukle.

etimokart.py (masaustu) · main.py + core.py (Android) · api.py, hata_kaydi.py (ortak) · paketleme/ (deb, rpm, Windows ve macOS imzalama) · belgeler/ (kilavuz, gizlilik, teknik ozet)
