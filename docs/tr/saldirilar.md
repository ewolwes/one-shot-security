# Saldırı tablosu

**Türkçe** | [English](../en/attacks.md)

![25 saldırı](../img/map-tr.png)

Tarama bulur, siz düzeltirsiniz. `shield` satırları [kalkan](kalkan.md) açıkken geçerlidir.

| Saldırı | Ne yapılıyor | Kalan risk |
|---|---|---|
| SQL Injection | `scan` kodda arar, `shield` isteği süzer | WAF her kalıbı yakalamaz, kodu düzeltin |
| XSS | `scan` arar, `shield` süzer, `web` CSP'yi denetler | Aynı |
| Command Injection | `scan` arar, `shield` süzer | Aynı |
| CSRF | `scan` kapatılmış korumayı arar, `shield` çereze SameSite ekler | Token korumasını uygulama yapmalı |
| Session Hijacking | `scan` ve `web` zayıf çerezi arar, `shield` Secure ve HttpOnly ekler | Cihazdaki zararlı yazılım çerezi yine çalabilir |
| IDOR | `scan` şüpheli kalıpları gösterir | Yetki kontrolünü elle test edin |
| Man-in-the-Middle | `scan` kapatılmış TLS doğrulamasını, `web` eksik HSTS'yi arar | Sertifikayı siz kurarsınız |
| Evil Twin Wi-Fi | `device` şifresiz ağa kendiliğinden bağlanan bilgisayarı bulur, kontrol listesi | Sahte ağı tespit etmez |
| DNS Spoofing | `web` DNSSEC ve CAA'yı denetler | Alan adı panelinde siz açarsınız |
| DDoS | `shield` adres başına hız sınırı koyar | Büyük saldırı için CDN gerekir |
| ARP Spoofing | `gateway` geçidin donanım adresi değişince haber verir, kontrol listesi | Engellemez. VPS'te ağı sağlayıcı, ofiste ağ cihazı korur |
| Packet Sniffing | `web` https yönlendirmesini denetler, kontrol listesi | Yerel ağı siz korursunuz |
| Phishing | `web` SPF ve DMARC'ı denetler, kontrol listesi | Yalnız sizin adınıza atılan sahte postayı azaltır |
| Spear Phishing | Aynı | İnsan dikkati gerekir |
| Smishing | `link` bağlantıyı resmî zararlı adres listesinde arar, [ekip yönergesi](ekip-yonergesi.md) | Yeni sahte site listede olmayabilir |
| Pretexting | [Ekip yönergesi](ekip-yonergesi.md), kontrol listesi | Program engelleyemez |
| Baiting | Kontrol listesi | Program engelleyemez |
| Tailgating | `device` ekran kilidini ve disk şifrelemeyi denetler, kontrol listesi | Kapı için fiziksel önlem gerekir |
| Ransomware | `backup` şifreli ve doğrulanmış yedek alır, kontrol listesi | Bulaşmayı önlemez, geri dönmeyi sağlar |
| Trojan | `scan` bilinen zararlı paketleri bulur, kontrol listesi | Yeni çıkan zararlıyı tanımaz |
| Keylogger | `server` değiştirilmiş SSH ve PAM dosyalarını bulur, `device` kendiliğinden başlayan programları listeler | İyi gizlenen zararlıyı ve araya takılan cihazı görmez. İki adımlı giriş gerekir |
| Brute Force | `shield` web girişini sınırlar, `fail2ban` SSH'de deneyeni yasaklar, `scan` zayıf parola özetini arar, bot kontrolü botları ayırır | Uygulamada hesap kilidi de olmalı |
| Credential Stuffing | `password` sızmış parolayı bulur, `shield` sınırlar, bot kontrolü botları ayırır | Çok adresli saldırıya iki adımlı giriş gerekir |
| Password Spraying | `shield` sınırlar, bot kontrolü botları ayırır | Aynı |
| Vulnerability Scanning | `shield` açık arayan isteği engeller, `fail2ban` tekrarlayan adresi yasaklar | Adres değiştiren bot yeniden dener, açığı kapatın |

Programla çözülmeyenler: [Kontrol listesi](kontrol-listesi.md)
