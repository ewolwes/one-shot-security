# Ekip güvenlik yönergesi

**Türkçe** | [English](../en/team-policy.md)

Tek sayfadır. Köşeli parantezleri doldurun, yazdırın, herkese imzalatın. Sunucu veya sitede yetkisi olan herkes içindir.

**Kurum:** [ad]  **Sorumlu:** [ad]  **Bildirim adresi:** [telefon ve e-posta]  **Tarih:** [tarih]

## Telefon ve mesaj (Pretexting, Smishing)

1. Parola, doğrulama kodu ve SSH anahtarı kimseye verilmez. Yönetici, destek veya sağlayıcı bile istese verilmez.
2. "Destekten arıyorum" diyene işlem yapılmaz. Telefon kapatılır, kayıtlı numaradan veya sağlayıcının panelinden geri dönülür.
3. IBAN ve ödeme değişikliği, kişinin önceden kayıtlı numarası aranarak doğrulanır. Mesajdaki numara kullanılmaz.
4. Mesajdaki bağlantı açılmaz, sitenin adresi elle yazılır. Şüphede: `oneshot link "adres"`
5. "Hemen yapılmalı" baskısı işlemi hızlandırmaz, ikinci kişinin onayını gerektirir.

## Sunucu (VPS)

1. Sağlayıcı, alan adı ve GitHub hesaplarında iki adımlı giriş açıktır. SMS yerine uygulama, passkey veya donanım anahtarı kullanılır.
2. Sunucuya yalnız kişiye özel SSH anahtarıyla girilir. Anahtar paylaşılmaz, parolayla korunur.
3. İşten ayrılanın anahtarı ve hesapları aynı gün silinir.
4. `oneshot server` ayda bir çalıştırılır, eksikler bir kişiye verilir.
5. Yedekten geri dönüş üç ayda bir denenir.

## Bilgisayar ve ofis (Evil Twin, Baiting, Tailgating, Keylogger)

1. Masadan kalkınca ekran kilitlenir. Diskler şifrelidir.
2. Ortak Wi-Fi yerine telefon interneti veya VPN kullanılır.
3. Bulunan USB bellek takılmaz, sorumluya verilir.
4. Program yalnız yayıncının sitesinden veya mağazadan kurulur.
5. Kapıdan herkes kendi kartıyla girer, ziyaretçiye eşlik edilir.

## Şüpheli bir şey olursa

1. Hemen bildirim adresine yazın. Yanlış alarm için kimse suçlanmaz.
2. Parola girdiyseniz başka bir cihazdan değiştirin, açık oturumları kapatın.
3. Sunucuyu kapatmayın, kayıtlar silinebilir. Kayıtları alın: `oneshot logs export olay.tar.gz`

| Ad | İmza | Tarih |
|---|---|---|
| | | |
| | | |
| | | |
