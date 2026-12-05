# Etimokart - Teknik Özet

**Etimokart**, Türkçe kelimelerin kökenini (etimoloji) tahmin etmeye dayalı çok oyunculu bir kelime oyunudur.

## Mimari
- **Sunucu:** Raspberry Pi üzerinde çalışır ve Cloudflare Tunnel ile internete açılır. Oyun kuralları ve puanlama sunucudadır; puan hesabı istemcide değil sunucuda yapılır.
- **İstemciler:** Python ile yazılmış, aynı `api.py` dosyasını ortak kullanan iki arayüz:
  - Masaüstü: Tkinter (Windows, macOS, Linux, Raspberry Pi, Chromebook)
  - Android: Kivy
- İstemci–sunucu iletişimi JSON + HTTPS (`urllib`, yalnızca standart kütüphane).

## Özellikler
- Hesap: kayıt, giriş, çıkış, hesap silme.
- Oyun: kolay (99 kelime, 10 can), orta (107 kelime, 5 can), zor (51 kelime, 3 can). Doğru tahmin 100, ipucu 25, cevabı göster 50 puan değerindedir.
- Liderlik tablosu, mağaza (satın alma ve kuşanma), arkadaş listesi ve arkadaşlarla düello.
- Otomatik hata kaydı (`hata.txt`), koyu/açık tema.

## Dağıtım
Tek bir GitHub Actions iş akışı (`.github/workflows/build.yml`) şunları üretir: Windows (kurulum sihirbazı ve taşınabilir exe, Windows 7–11), macOS (.dmg, Apple Silicon ve Intel), Debian/Ubuntu, Pardus, Chromebook ve Raspberry Pi için `.deb` (amd64, arm64, armhf), Fedora için `.rpm`, Android için `.apk` ve Google Play için `.aab`. Her sürüm `SHA256SUMS.txt` ile gelir.
