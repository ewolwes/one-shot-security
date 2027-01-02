# Kalkan

**Türkçe** | [English](../en/shield.md)

![Kalkan isteği nasıl süzer](../img/shield-tr.png)

Kalkan, uygulamanızın önünde çalışan bir web güvenlik duvarıdır (WAF): ModSecurity ve OWASP CRS kuralları. Docker gerekir.

```bash
./.oneshot/oneshot shield http://localhost:3000
./.oneshot/oneshot shield test
```

## Uygulamanız Docker'daysa

En güvenli yol budur: uygulamanın portu dışarıya hiç açılmaz, kalkan onun ağına girer.

```bash
SHIELD_NETWORK=proje_default ./.oneshot/oneshot shield http://app:3000
```

Ağ adları: `docker network ls`. Uygulama Linux'ta doğrudan çalışıyorsa ve yalnız `127.0.0.1` dinliyorsa kalkan ona ulaşamaz; `172.17.0.1` adresini dinletin.

## Ayarlar

`oneshot setup` ile sorularla, ya da komutun başına yazarak değiştirilir. Ayarlar hatırlanır.

| Ayar | Standart | Anlamı |
|---|---|---|
| `SHIELD_MODE` | `On` | `DetectionOnly`: engellemez, yalnız kaydeder. Hız sınırı yine çalışır |
| `SHIELD_PORT` | `8080` | Ziyaretçinin geldiği port |
| `SHIELD_BIND` | `127.0.0.1` | Dinlenen adres |
| `SHIELD_LOGIN_RATE` | `10` | Bir adresin dakikadaki giriş denemesi |
| `SHIELD_CHANNEL` | `lts` | `current`: yeni saldırı kuralları da gelir |
| `SHIELD_PARANOIA` | `1` | 1-4. Yükseldikçe sıkılaşır, yanlış alarm artar |
| `SHIELD_NETWORK` | `-` | Uygulamanın Docker ağı |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | Öndeki HTTPS vekilinin adresi |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | Vekilin ziyaretçi adresini yazdığı başlık |

Giriş sayfası için bot kontrolü ve alan denetimi: [Giriş koruması](giris-koruma.md)

## Canlıya alma

1. `SHIELD_MODE=DetectionOnly` ile başlayın, birkaç gün `oneshot logs shield` çıktısını izleyin.
2. Yanlış alarmları düzeltin, sonra `SHIELD_MODE=On ./.oneshot/oneshot shield restart`.
3. Öne HTTPS veren bir vekil koyun (Caddy, Traefik, Cloudflare) ve `SHIELD_TRUSTED_PROXY` değerini girin. Girmezseniz bütün ziyaretçiler tek adres sayılır.
4. Uygulamanın kendi portunu internete kapatın, yoksa kalkan atlanır.

## Yanlış alarm

Kayıttaki kural numarasını bulun. `.oneshot/shield/custom/rules-before.conf` dosyasında yalnız o kuralı, yalnız o alan için kapatın:

```
SecRule REQUEST_URI "@beginsWith /blog/kaydet" "id:10100,phase:1,pass,nolog,ctl:ruleRemoveTargetById=941100;ARGS:icerik"
```

Sonra `shield restart` ve `shield test`. Kendi kurallarınıza 10000-99999 arası numara verin. Güncellemeler `custom` klasörüne dokunmaz.

## Bilinen sınırlar

- macOS ve Windows'ta Docker Desktop bütün ziyaretçileri tek adres gösterebilir.
- Çerezlere `SameSite=Lax` yazılır. Başka siteden giriş kullanıyorsanız `shield/custom/nginx.conf` ile değiştirin.
- Bant genişliğini dolduran DDoS saldırısı için CDN gerekir.
