# Etimokart - Kurulum Kılavuzu

Hangi dosyayı indireceğini seç. Dosya adlarındaki `1.0` sürüm numarasıdır.

| Sistem | Dosya | Nasıl kurulur |
|---|---|---|
| Windows 10 / 11 | `Etimokart-Kurulum-1.0.exe` | Çift tıkla, sihirbazı izle. Kurulum istemeyen için `...-Windows-10-11-Tasinabilir.exe` doğrudan çalışır. |
| Windows 7 / 8 | `...-Windows-7-8.exe` | Çift tıkla (kurulum gerekmez). |
| macOS | `...-macOS-AppleSilicon.dmg` (M1/M2/M3/M4) veya `...-macOS-Intel.dmg` | Dosyayı aç, Etimokart'ı **Uygulamalar** klasörüne sürükle. İlk açılışta uygulamaya sağ tıkla → **Aç**. |
| Android 5.0 ve üstü | `...-Android.apk` | Telefona kopyala, aç, "bilinmeyen kaynaklardan yükleme"ye izin ver. |
| Debian / Ubuntu / Linux Mint | `...-Debian-Ubuntu-amd64.deb` | `sudo apt install ./Etimokart-5.0-Debian-Ubuntu-amd64.deb` |
| Pardus | `...-Pardus-amd64.deb` | Dosyaya çift tıkla → Paket Yükleyici, ya da `sudo apt install ./Etimokart-5.0-Pardus-amd64.deb` |
| Fedora | `...-Fedora-x86_64.rpm` | `sudo dnf install ./Etimokart-5.0-Fedora-x86_64.rpm` |
| Raspberry Pi (64 bit işletim sistemi) | `...-RaspberryPi-arm64.deb` | `sudo apt install ./Etimokart-5.0-RaspberryPi-arm64.deb` |
| Raspberry Pi (32 bit işletim sistemi) | `...-RaspberryPi-armhf.deb` | `sudo apt install ./Etimokart-5.0-RaspberryPi-armhf.deb` |
| Chromebook | `...-Chromebook-amd64.deb` (Intel/AMD) veya `...-Chromebook-ARM64.deb` (ARM) | Aşağıya bak |

**Raspberry Pi 32 mi 64 mü?** Terminalde `dpkg --print-architecture` yaz: `arm64` ise 64 bit, `armhf` ise 32 bit paketi kullan.

## Chromebook
1. **Ayarlar → Gelişmiş → Geliştiriciler → Linux geliştirme ortamı → Aç** (bir kez).
2. `.deb` dosyasını **Dosyalar** uygulamasında Linux dosyalarına taşı, üzerine çift tıkla ve **Yükle**'ye bas. Ya da Linux terminalinde `sudo apt install ./dosya.deb`.
3. Hangi paketi alacağını bilmiyorsan Linux terminalinde `uname -m` yaz: `x86_64` → `amd64`, `aarch64` → `ARM64`.
4. Google Play'li Chromebook'larda Android sürümü (`.apk`) da çalışır.

## Kaldırma
- Debian / Ubuntu / Pardus / Raspberry Pi / Chromebook: `sudo apt remove etimokart`
- Fedora: `sudo dnf remove etimokart`
- Windows: Ayarlar → Uygulamalar. macOS: Etimokart'ı Çöp'e at.

## Linux uyumluluğu
Paketler Ubuntu 22.04 üzerinde derlenir: Ubuntu 22.04+, Debian 12+, Pardus 23+, Fedora 36+ ve Raspberry Pi OS (Bookworm) ve sonrası ile uyumludur. Pardus, Debian tabanlıdır; aynı `.deb` paketi çalışır. Daha eski sürümler (Debian 11, Pardus 21, Ubuntu 20.04) desteklenmez; onlarda `calistir.sh` ile kaynak koddan çalıştır.

## Dosyanın bozulmadığını ve bize ait olduğunu doğrulama
1. **SHA256:** `SHA256SUMS.txt` içindeki değer, indirdiğin dosyanınkiyle aynı olmalı. Linux/macOS: `sha256sum dosya` · Windows PowerShell: `Get-FileHash dosya`
2. **GPG imzası:** Ayrı imza dosyası yoktur. İmza `SHA256SUMS.txt` dosyasının içindedir; rpm paketlerinin imzası paketin içine gömülüdür.
   ```
   gpg --import etimokart-gpg-acik.asc
   gpg --verify SHA256SUMS.txt
   sha256sum --ignore-missing -c SHA256SUMS.txt
   ```
   İlk komut "Good signature" yazmalı ve parmak izi `GPG_PARMAK_IZI.txt` ile aynı olmalı. İkinci komut indirdiğin dosyalar için "OK" yazmalı. (Anahtarı güvenilir saymadığın için "not certified" uyarısı normaldir.)
3. **Windows:** exe'ye sağ tık → Özellikler → Dijital İmzalar sekmesi.
4. **Android:** APK, Etimokart'ın kendi anahtarıyla imzalıdır; aynı anahtarla imzalı yeni sürümler eskisinin üstüne güncelleme olarak kurulur.

## Veri ve hata dosyaları
Ayarlar ve `hata.txt`: Windows `%APPDATA%\etimokart`, macOS `~/Library/Application Support/Etimokart`, Linux `~/.config/etimokart`.
Bir sorun olursa `hata.txt` içeriğini gönder.

## Windows / macOS güvenlik uyarısı
Dosyalar imzalıdır ama imza, ücretli bir sertifika otoritesinden alınmış bir sertifikayla atılmadıysa Windows SmartScreen "Bilinmeyen yayımcı", macOS Gatekeeper "doğrulanamadı" uyarısını göstermeye devam eder. Bu, uygulamanın zararlı olduğu anlamına gelmez.
- Windows: **Daha fazla bilgi → Yine de çalıştır**
- macOS: uygulamaya sağ tık → **Aç** (gerekirse Sistem Ayarları → Gizlilik ve Güvenlik → **Yine de Aç**)
