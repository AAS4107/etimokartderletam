# Etimokart uygulamaları

- `android/`: siteyi içinde taşıyan küçük Android uygulaması (Java, ek kütüphane yok). Veriler `https://api.etimokart.com.tr` sunucusundan gelir.
- `masaustu/`: Windows, macOS ve Linux için tek dosyalık C++ başlatıcı. Siteyi Edge, Chrome, Chromium veya Brave ile ayrı pencerede açar; yoksa varsayılan tarayıcıda.
- `paketleme/`: deb, rpm, dmg, Windows kurulum ve imzalama.

## Derleme

Actions > "Etimokart derle ve imzala" > Run workflow. İmza anahtarları yoksa önce `anahtar_olustur` kutusuyla (depo özelken) üretilip secret olarak eklenir.

Sunucu adresini değiştirmek için `api_url` alanını doldurun; bilgisayarda `ETIMOKART_ADRES` ortam değişkeni de kullanılabilir.
