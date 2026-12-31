# Etimokart teknik özet

Etimokart bir Türkçe kelime kökeni oyunudur. Ekranda kelimenin eski biçimi çıkar, oyuncu bugünkü hâlini yazar.

## Yapı

Sunucu Python ile yazıldı ve SQLite kullanır. Oyun kuralları ve puan hesabı sunucudadır. Site tek bir HTML dosyasıdır.

Android uygulaması (Kotlin) siteyi içinde taşır. Windows, macOS ve Linux sürümü küçük bir C++ başlatıcıdır ve siteyi ayrı bir pencerede açar. Hepsi aynı sunucuya bağlanır.

## Oyun

Kolay seviyede 10, ortada 5, zorda 3 can vardır. Doğru tahmin 100 puan kazandırır. İpucu 25, cevabı göstermek 50 puan götürür.

Sitede hesap, sıralama, mağaza, Etimoyol, görevler, başarımlar, arkadaşlar, kapışma ve Etimozeka bulunur.

## Derleme

`.github/workflows/build.yml` Windows, macOS, Linux (deb ve rpm), Android (apk ve aab) paketlerini üretir. Her sürümde `SHA256SUMS.txt` bulunur.
