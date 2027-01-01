# Kayıtlar

**Türkçe** | [English](../en/logs.md)

![Kayıtlar nereye yazılır](../img/logs-tr.png)

Hepsi tek klasördedir: `.oneshot/monitor/logs`. Klasörü yalnız kuran kullanıcı okuyabilir.

```bash
./.oneshot/oneshot logs            # son işlemler
./.oneshot/oneshot logs report     # engellenen ve yasaklanan adresler
./.oneshot/oneshot logs scan       # son taramanın çıktısı
```

## Her araç için yöntem

| Araç | Dosya | Ne yazılır | Ne zaman bakılır |
|---|---|---|---|
| scan, web, verify | `scan/`, `web/`, `verify/` | Bulgular ve özet. Gizli bilginin kendisi yazılmaz | Her çalıştırmadan sonra bulguları kapatın |
| backup, restore | `backup/`, `restore/` | Yedek sonucu ve doğrulama | Haftada bir: son yedek başarılı mı |
| update, install | `update/`, `install/` | Eski ve yeni sürüm, geri alma nedeni | Otomatik güncelleme açıksa haftada bir |
| shield | `shield/access.json` | Her istek: zaman, adres, yol, sonuç, süre | Günlük: 403, 429 ve 5xx artışı |
| shield | `shield/error.log`, `audit.json` | Engellenen istek ve kural numarası | Günlük: `logs report` |
| fail2ban | `fail2ban/fail2ban.log` | Yasak ve yasak kaldırma | Günlük: `logs report` |
| hook, tool, shield, fail2ban, skills | `events.jsonl` | Her komut: zaman, kullanıcı, sonuç, süre | Olay incelerken |
| password | - | Bilerek kaydedilmez | - |

## Saklama ve büyüme

- Komut kayıtları 90 gün tutulur (`ONESHOT_LOG_DAYS`).
- Kalkanın her dosyası 20 MB olunca döner, 5 eski kopya kalır. Yoğun sitede bu birkaç gün demektir; uzun saklamak için merkezi sunucuya gönderin.
- `fail2ban.log` dosyasını işletim sistemi döndürür.

## Kişisel veri

- Kayıtlarda IP adresi bulunur; bu kişisel veridir. Gerekenden uzun saklamayın, herkese açık yere koymayın.
- Erişim kaydına adresin `?` sonrası yazılmaz. Ama engellenen isteğin eşleşen parçası ve adresi `error.log` ile `audit.json` içine geçebilir.
- Türkiye'de barındırma (yer sağlayıcılığı) yapıyorsanız [5651 sayılı Kanun](https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatNo=5651&MevzuatTertip=5&MevzuatTur=1) trafik bilgisi için ayrı saklama süresi ve bütünlük şartı koyar. Bu paket o yükümlülüğü tek başına karşılamaz, hukukçunuza danışın.

## Merkezi sunucuya gönderme

Sunucuyu ele geçiren kişi oradaki kayıtları silebilir. Kopyasını başka makineye gönderin:

1. `oneshot setup` içinde sistem günlüğü sorusuna "Evet" deyin. Olaylar `one-shot-security` etiketiyle syslog'a da yazılır.
2. rsyslog veya kullandığınız toplayıcı ile TLS üzerinden merkezi sunucuya iletin.
3. Kalkan dosyaları JSON'dur; `access.json` ve `audit.json` dosyalarını aynı toplayıcıya ekleyin.

## Saldırı anında

1. **Kanıtı saklayın:** `./.oneshot/oneshot logs export olay.tar.gz`. Yanında SHA-256 özeti de oluşur. İkisini başka makineye kopyalayın.
2. **Bakın:** `logs report` ile adresi bulun. `access.json` içinde o adresin 200 dönen istekleri var mı?
3. **Durdurun:** adresi yasaklayın, sızan anahtarları iptal edin, açıklı sayfayı [geçici kuralla](guncelleme.md) kapatın.
4. **Düzeltin:** açığı giderin, temiz yedekten dönün, parolaları yenileyin.
5. **Yazın:** ne oldu, ne zaman fark edildi, ne değişecek.

Dayanak: [OWASP Logging Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html), [NIST SP 800-92](https://doi.org/10.6028/NIST.SP.800-92), [CISA](https://www.cisa.gov/resources-tools/resources/best-practices-event-logging-and-threat-detection)
