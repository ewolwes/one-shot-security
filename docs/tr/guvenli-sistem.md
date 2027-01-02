# Güvenli sistem rehberi

**Türkçe** | [English](../en/secure-system.md)

![Güvenli sistem](../img/secure-tr.png)

Sırayla yapın. Her katman, bir öncekinin kaçırdığını yakalamak içindir.

## 1. Docker ağlarını ayırın

| Ağ | Kim var | İnternete çıkar mı |
|---|---|---|
| `front` | Kalkan ve uygulama | Evet |
| `data` (`internal: true`) | Uygulama ve veritabanı | Hayır |

Böylece kalkan veritabanını göremez, veritabanı da dışarıya veri gönderemez. Çalışan örnek: [examples/secure-stack](../../examples/secure-stack/compose.yaml)

```bash
cp -R .oneshot/examples/secure-stack guvenli && cd guvenli
head -c 24 /dev/urandom | base64 > db_password.txt && chmod 644 db_password.txt
docker compose up -d --wait
cd ..
SHIELD_NETWORK=secure-stack_front ./.oneshot/oneshot shield http://app:8080
./.oneshot/oneshot shield test
```

Örnekteki `app` imajını kendi uygulamanızla değiştirin.

## 2. Kapsayıcıları kısıtlayın

| Ayar | Neden |
|---|---|
| `ports:` yazmayın | Uygulamaya ve veritabanına yalnız iç ağdan ulaşılır |
| Root olmayan kullanıcı | Ele geçirilen uygulama daha az şey yapabilir |
| `cap_drop: [ALL]`, `no-new-privileges` | Yetki yükseltmeyi zorlaştırır |
| `read_only: true` | Saldırgan dosya bırakamaz |
| `mem_limit`, `pids_limit` | Tek kapsayıcı sunucuyu kilitleyemez |
| `secrets:` | Parola, ortam değişkeninde ve imajda durmaz |
| `docker.sock` bağlamayın | Bağlanırsa kapsayıcı bütün sunucuyu yönetebilir |

Örnek kolaylık için sürüm etiketi kullanır. Canlıda imajı özetiyle sabitleyin: `imaj:etiket@sha256:...`

> [!WARNING]
> Docker'ın `ports:` ile açtığı port, `ufw` kurallarını atlar. Yalnız sunucunun kendisi kullanacaksa `127.0.0.1:8080:8080` yazın.

## 3. Sunucuyu sıkılaştırın

- [ ] İnternete yalnız 80, 443 ve SSH portu açık.
- [ ] SSH'de önce anahtarla girişi deneyin, sonra `PasswordAuthentication no` yazın.
- [ ] Güvenlik güncellemeleri otomatik (Debian ve Ubuntu: `unattended-upgrades`).
- [ ] `./.oneshot/oneshot fail2ban on` çalışıyor.
- [ ] `./.oneshot/oneshot server` eksik göstermiyor: [Sunucu denetimi](sunucu-denetimi.md)
- [ ] Yönetim panelleri yalnız VPN üzerinden açılıyor.

## 4. Öne HTTPS koyun

Caddy, Traefik veya Cloudflare kullanın. Kalkana vekilin adresini verin: `SHIELD_TRUSTED_PROXY`. Sonra `./.oneshot/oneshot web https://siteniz.com` ile denetleyin.

## 5. Kodu güvenli yazın

| Saldırı | Yanlış | Doğru |
|---|---|---|
| SQL Injection | `"... WHERE id=" + id` | `execute("... WHERE id=%s", (id,))` |
| XSS | `innerHTML = metin` | `textContent = metin` |
| Command Injection | `os.system("ping " + host)` | `subprocess.run(["ping", "--", host])` |
| IDOR | `WHERE id = ?` | `WHERE id = ? AND sahip = ?` |

Uygulamanın veritabanı hesabı yalnız kendi tablolarına erişsin, yönetici olmasın.

## 6. Yedekleyin ve deneyin

Yedek başka makinede dursun, bir kopyası bağlı olmasın. Üç ayda bir `oneshot restore` ile geri dönmeyi deneyin.

## 7. İzleyin ve güncelleyin

`oneshot logs report` çıktısına her gün bakın ([Kayıtlar](kayitlar.md)) ve paketi güncel tutun ([Güncelleme](guncelleme.md)).

## OWASP Top 10:2025 karşılığı

| Risk | Bu pakette | Sizin yapacağınız |
|---|---|---|
| A01 Broken Access Control | `scan` şüpheli kalıbı gösterir | Her sorguda kaydın sahibini kontrol edin |
| A02 Security Misconfiguration | `web`, `shield` | Örnek hesapları silin, hata ayrıntısını kapatın |
| A03 Software Supply Chain Failures | `scan`, `verify`, sabit özetler | Kilit dosyası kullanın, yeni sürümü birkaç gün bekletin |
| A04 Cryptographic Failures | `scan`, `web`, `backup` | HTTPS, parolada Argon2id veya bcrypt |
| A05 Injection | `scan`, `shield` | Parametreli sorgu, çıktıda kaçışlama |
| A06 Insecure Design | - | Yazmadan önce "bunu kim, nasıl kötüye kullanır" diye sorun |
| A07 Authentication Failures | `password`, `shield`, `fail2ban` | İki adımlı giriş, hesap kilidi |
| A08 Software or Data Integrity Failures | `verify`, `update` | İmzasız güncellemeyi ve dışarıdan gelen nesneyi kabul etmeyin |
| A09 Security Logging and Alerting Failures | `logs` | Kaydı başka makineye gönderin, uyarı kurun |
| A10 Mishandling of Exceptional Conditions | - | Hata olunca kapalı kalın: kontrol çalışmazsa izin vermeyin |

Dayanak: [OWASP Docker Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html), [OWASP Top 10:2025](https://owasp.org/Top10/2025/), [Docker: packet filtering](https://docs.docker.com/engine/network/packet-filtering-firewalls/)
