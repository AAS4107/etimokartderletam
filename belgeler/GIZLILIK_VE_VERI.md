# Etimokart - Gizlilik ve Veri Notu (TASLAK)

Bu belge, istemci uygulamasının (masaüstü ve Android) kaynak koduna göre hazırlanmıştır. Sunucu tarafını kapsamaz; `[DOLDUR]` ile işaretli yerleri kendi sunucuna göre tamamla. Hukuki metin (KVKK aydınlatma metni) için uzman görüşü al.

## Cihazda saklanan veriler
- `ayar.json`: oturum anahtarı (token), kullanıcı adı ve tema (koyu/açık) tercihi.
- **Şifre cihazda asla saklanmaz.**
- `hata.txt`: uygulama hata verirse hatanın teknik ayrıntısı, tarih, Python sürümü ve işletim sistemi adı. Otomatik olarak gönderilmez; kullanıcı isterse kendisi paylaşır. 512 KB'ı aşınca eski dosya yedeklenir.
- Konum: Windows `%APPDATA%\etimokart`, macOS `~/Library/Application Support/Etimokart`, Linux `~/.config/etimokart`, Android uygulamanın özel klasörü.

## Sunucuya gönderilen veriler
- Bağlantı HTTPS ile `api.etimokart.com.tr` adresine yapılır.
- Kayıt ve giriş sırasında kullanıcı adı ve şifre; oyun sırasında seçilen seviye, tahminler, ipucu ve cevap isteği; arkadaşlık ve düello istekleri.
- Kullanıcı kendi hesabını uygulamadan silebilir (hesap silme, şifre ile onay).
- Sunucuda saklanan veriler, saklama süresi, şifrelerin saklanma yöntemi: `[DOLDUR]`
- Veri sorumlusu ve iletişim: `[DOLDUR]`

## Reklam / takip
Kaynak kodda reklam veya üçüncü taraf takip kütüphanesi yoktur. Android uygulaması yalnızca `INTERNET` iznini ister.
