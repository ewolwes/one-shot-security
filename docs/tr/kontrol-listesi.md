# İnsan ve fiziksel saldırılar için kontrol listesi

**Türkçe** | [English](../en/checklist.md)

Bu saldırıları bir program tek başına engelleyemez. Bir kısmını [denetleyen komutlar](sunucu-denetimi.md) vardır, ekip için [hazır yönerge](ekip-yonergesi.md) kullanabilirsiniz. Her maddeyi bir kişiye verin ve tarih yazın.

## Oltalama: Phishing, Spear Phishing, Smishing

- [ ] Bütün hesaplarda iki adımlı giriş açık. Yönetici hesaplarında donanım anahtarı veya passkey var (SMS değil).
- [ ] Parola yöneticisi kullanılıyor. Yönetici, sahte adreste parolayı doldurmaz; doldurmuyorsa durun.
- [ ] Ödeme ve IBAN değişikliği, kayıtlı numaradan aranarak doğrulanıyor.
- [ ] Gelen SMS'teki bağlantı açılmıyor, kurumun sitesi elle yazılıyor.
- [ ] Şüpheli mesajın bildirileceği tek bir adres var ve herkes biliyor.
- [ ] `oneshot web` çıktısında SPF ve DMARC tamam.

## Kandırma: Pretexting, Baiting, Tailgating

- [ ] Bilgi işlem hiçbir zaman parola veya doğrulama kodu sormaz; herkes bunu biliyor.
- [ ] "Destekten arıyorum" diyen kişi, kayıtlı numaradan geri aranıyor.
- [ ] Bulunan USB bellek takılmıyor, bilgi işleme veriliyor. Otomatik çalıştırma kapalı.
- [ ] Kapıdan herkes kendi kartıyla geçiyor, ziyaretçiye eşlik ediliyor.
- [ ] Ekranlar boşta kalınca kilitleniyor, sunucu odası kilitli.

## Ağ: Evil Twin Wi-Fi, ARP Spoofing, Packet Sniffing

- [ ] Şirket Wi-Fi ağı WPA3 veya WPA2-Enterprise. Misafir ağı ayrı.
- [ ] Cihazlarda açık ağlara otomatik bağlanma kapalı.
- [ ] Ortak ağda VPN veya telefon interneti kullanılıyor.
- [ ] Yönetilebilir anahtarlarda DHCP Snooping ve Dynamic ARP Inspection açık.
- [ ] Yönetim panelleri yalnız HTTPS veya SSH ile açılıyor; Telnet ve FTP kapalı.

## Zararlı yazılım: Ransomware, Trojan, Keylogger

- [ ] Günlük işler yönetici olmayan hesapla yapılıyor.
- [ ] Antivirüs açık (Windows'ta Microsoft Defender yeterli başlangıçtır), güncellemeler otomatik.
- [ ] Programlar yalnız yayıncının sitesinden veya mağazadan iniyor.
- [ ] 3 kopya yedek, 2 farklı ortam, 1 tanesi bağlı değil.
- [ ] Yedekten geri dönüş son 3 ayda denendi (`oneshot restore`).
