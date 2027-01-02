# Menü

**Türkçe** | [English](../en/menu.md)

İki menü vardır: kurulum menüsü (soru sorar) ve komut listesi (`oneshot help`).

## Kurulum menüsü

İlk kurulumda kendiliğinden, sonra `./.oneshot/oneshot setup` ile açılır. Önce dil sorulur, sonra ana sayfa gelir:

```
  One Shot Security
  -----------------

  Kod
   [x]  1  Opengrep        Kod hatalarini arar: SQL Injection, XSS      Butun bulgular
   [x]  2  Gitleaks        Kodda unutulan parola ve anahtarlari bulur
   [x]  3  OSV-Scanner     Acikli ve zararli paketleri bulur
   [x]  4  Git Hook        Parola iceren commit'i durdurur

  Canli Site ve Giris
   [ ]  5  Kalkan (WAF)    Canli istekleri suzer: SQL Injection, XSS
   [ ]  6  Bot Kontrolu    Bot mu insan mi bakar, Cloudflare Turnstile
   [ ]  7  Giris Alanlari  Kullanici adi ve parola uzunlugunu denetler
   [ ]  8  Fail2ban        Saldiran adresi yasaklar (sudo ister)

  Denetim
   [ ]  9  Gecit Uyarisi   ARP Spoofing suphesini haber verir
   [x] 10  Sunucu Denetimi SSH, port, guncelleme ve hesaplara bakar     Elle calisir
   [x] 11  Bilgisayar      Disk, Wi-Fi, ekran kilidine bakar            Hepsine bakar
   [x] 12  Baglanti        Supheli adresi zararli listesinde arar       Resmi liste

  Yedek ve Bakim
   [x] 13  Restic          Sifreli yedek alir                           Hedef secilmedi
   [ ] 14  Oto Guncelleme  Her gece gunceller, sorunda geri doner
   [ ] 15  AI Skills       Yapay zeka yardimcilari icin talimatlar
   [x] 16  Kayitlar        Ne oldu, kim engellendi                      90 gun

  Numara: Ekle, ayarla veya cikar    A: Hepsini ekle    Enter: Kur    Q: Vazgec
  >
```

![Ana sayfa](../img/setup-tr.png)

| Tuş | Ne yapar |
|---|---|
| Numara | Seçili değilse ekler ve ayarlarını sorar. Seçiliyse ayarını değiştirir, çıkarır veya geri döner |
| Birden çok numara: `5 6 7` | Sırayla açar |
| `A` | Hepsini ekler |
| Enter | Kurulumu başlatır. Sorularda görünen değeri bırakır |
| `Q` | Hiçbir şey değiştirmeden çıkar |
| `-` | Yazılı bir ayarı boşaltır (soru içinde) |

Listede olmayan parça makinenizde kurulamaz: Git Hook için git projesi, Kalkan, Bot Kontrolü ve Giriş Alanları için Docker, Fail2ban için Debian veya Ubuntu, Geçit Uyarısı için crontab bulunan Linux gerekir.

## Her satırda ne sorulur

| Parça | Sorular | Ayrıntı |
|---|---|---|
| Opengrep | Bütün bulgular mı, yalnız kesin hatalar mı | [Kullanım](kullanim.md) |
| Gitleaks, OSV-Scanner, Git Hook | Soru yok, numara ekler veya çıkarır | [Kullanım](kullanim.md) |
| Kalkan (WAF) | Uygulama nerede, adresi, engelle veya izle, port, dakikada giriş denemesi, kural kanalı, sıkılık, öndeki vekil | [Kalkan](kalkan.md) |
| Bot Kontrolü | Yerleşik veya Cloudflare Turnstile, iki anahtar, hangi sayfalar, kaç dakika, muaf adresler | [Giriş koruması](giris-koruma.md) |
| Giriş Alanları | Kullanıcı adı uzunluğu ve karakterleri, parola uzunluğu, giriş sayfasının adresi | [Giriş koruması](giris-koruma.md) |
| Fail2ban | Kaç yanlış deneme, ne kadar sürede, ne kadar yasak, izinli adresler, web saldırganları | [fail2ban](fail2ban.md) |
| Restic | Yedeklerin yazılacağı yer | [Kullanım](kullanim.md) |
| Geçit Uyarısı | Kaç dakikada bir denetlensin | [Sunucu denetimi](sunucu-denetimi.md) |
| Sunucu Denetimi | Kendiliğinden çalışsın mı, saati, bilerek açık portlar, bakılmayacak bölümler | [Sunucu denetimi](sunucu-denetimi.md) |
| Bilgisayar | Bakılmayacak bölümler | [Sunucu denetimi](sunucu-denetimi.md#yönetici-bilgisayarı) |
| Bağlantı | Resmî listeye sorulsun mu, kendi engel listeniz | [Sunucu denetimi](sunucu-denetimi.md#şüpheli-bağlantı) |
| Oto Güncelleme, AI Skills | Soru yok, numara ekler veya çıkarır | [Güncelleme](guncelleme.md), [Skill'ler](skiller.md) |
| Kayıtlar | Kaç gün saklansın, sistem günlüğüne de gitsin mi | [Kayıtlar](kayitlar.md) |

Kalkan, Bot Kontrolü, Giriş Alanları ve Fail2ban önce standart ayarları gösterir. "Bu ayarlar uygun mu?" sorusunda Enter yeterlidir.

Sunucu Denetimi, Bilgisayar, Bağlantı ve Kayıtlar her zaman seçili görünür: kurulum istemezler, yalnız ayarları vardır.

Kalkanı çıkarırsanız, onun içinde çalışan Bot Kontrolü ve Giriş Alanları da çıkar.

## Komut menüsü

`./.oneshot/oneshot help` bütün komutları, `./.oneshot/oneshot help KOMUT` birini örnekleriyle gösterir. Tam liste: [Kullanım](kullanim.md). Ayarların hepsi: [Ayarlar](ayarlar.md)

![Komutlar](../img/commands-tr.png)
