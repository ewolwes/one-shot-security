# fail2ban

**Türkçe** | [English](../en/fail2ban.md)

Tekrar tekrar saldıran adresi güvenlik duvarında keser. Debian ve Ubuntu sunucular içindir, yönetici izni ister.

| Koruma | Neye bakar | Ne zaman yasaklar |
|---|---|---|
| `sshd` | SSH giriş kayıtları | 10 dakikada 5 yanlış deneme |
| `oneshot-web` | Kalkanın engellediği istekler | 10 dakikada 10 engellenen istek |

```bash
./.oneshot/oneshot fail2ban on                                   # standart ayarlar
F2B_MAXRETRY=3 F2B_BANTIME=1h ./.oneshot/oneshot fail2ban on     # daha sıkı
F2B_WEB=yes ./.oneshot/oneshot fail2ban on                       # web saldırganlarını da yasakla
./.oneshot/oneshot fail2ban test
```

## Ayarlar

| Ayar | Standart | Anlamı |
|---|---|---|
| `F2B_MAXRETRY` | `5` | Kaç yanlış SSH denemesinde yasaklansın |
| `F2B_FINDTIME` | `10m` | Denemeler ne kadar sürede sayılsın |
| `F2B_BANTIME` | `10m` | İlk yasak. Tekrarlayanda uzar, en çok 1 hafta |
| `F2B_ALLOW` | - | Hiç yasaklanmayacak adresler, virgülle ayrılır |
| `F2B_WEB` | `no` | Kalkana saldıranları da yasakla |

## Kendinizi dışarıda bırakmayın

- Bağlı olduğunuz adres kendiliğinden izinli listeye girer. Adresiniz değişiyorsa SSH'ye anahtarla girin.
- Kurarken açık SSH oturumunuzu kapatmayın, ikinci bir oturumla deneyin.
- Dışarıda kalırsanız sağlayıcınızın web konsolundan: `./.oneshot/oneshot fail2ban unban ADRES`

## Dosyalar

Ayar kalıpları `monitor/fail2ban/` içindedir, sisteme `/etc/fail2ban/` altına yazılır. Sizin fail2ban dosyalarınızın üzerine yazılmaz. `fail2ban off` yalnız bu paketin dosyalarını siler.

## Bilmeniz gerekenler

- **CVE-2026-109786:** Saldırgan özel bir kullanıcı adıyla başkasının adresini yasaklatabiliyordu. Düzeltme 2 Ocak 2027'de dağıtım paketlerinde yoktu, bu yüzden paket düzeltmeyi kendisi ekler ve testte dener.
- Cloudflare gibi bir CDN kullanıyorsanız web yasağı işe yaramaz, çünkü bağlantı CDN'den gelir. Yasağı CDN panelinden koyun.
- Çok adresli saldırıyı tek başına durdurmaz. Asıl çözüm SSH'de parolayı kapatıp anahtar kullanmaktır.
