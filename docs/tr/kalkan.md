# Kalkan

**Türkçe** | [English](../en/shield.md)

> [!CAUTION]
> Kalkanın süzme testleri aynı imaj ve ayarlarla geçti (21/21), ama Docker ile başlatma henüz denenmedi. O da geçene kadar canlıda kullanmayın.

![Kalkan isteği nasıl süzer](../img/shield-tr.png)

Kalkan, uygulamanızın önünde çalışan bir web güvenlik duvarıdır (WAF). Docker gerekir.

```bash
./.oneshot/oneshot shield http://localhost:3000
```

Kalkan `http://127.0.0.1:8080` adresinde açılır ve süzdüğü istekleri uygulamanıza iletir.

## Ayarlar

Ortam değişkeniyle verilir. Örnek: `SHIELD_MODE=DetectionOnly ./.oneshot/oneshot shield http://localhost:3000`

| Değişken | Varsayılan | Anlamı |
|---|---|---|
| `SHIELD_MODE` | `On` | `DetectionOnly` WAF'ı yalnız kayıt yapar hale getirir; hız sınırı yine çalışır |
| `SHIELD_BIND` | `127.0.0.1` | Dinlenen adres |
| `SHIELD_PORT` | `8080` | Dinlenen port |
| `SHIELD_PARANOIA` | `1` | 1-4 arası. Yükseldikçe daha sıkı olur, yanlış alarm artar |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | Kalkanın önündeki vekil sunucunun adresi |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | Vekilin ziyaretçi adresini yazdığı başlık |

## Canlıya alma

1. `SHIELD_MODE=DetectionOnly` ile başlayın ve birkaç gün kayıtları izleyin.
2. Yanlış alarm yoksa `On` yapın.
3. Kalkanın önüne HTTPS veren bir vekil koyun: Caddy, Traefik veya Cloudflare.
4. `SHIELD_TRUSTED_PROXY` değerini girin. Girmezseniz bütün ziyaretçiler tek adres sayılır ve birlikte sınırlanır.
5. Uygulamanın kendi portunu internete kapatın, yoksa kalkan atlanır.

## Bilinen sınırlar

- macOS ve Windows'ta Docker Desktop bütün ziyaretçileri tek adres gösterebilir.
- Çerezlere `SameSite=Lax` yazılır. Başka siteden giriş kullanıyorsanız `shield/limits.conf` dosyasını değiştirin.
- Bant genişliğini dolduran DDoS saldırısını durdurmaz, bunun için CDN gerekir.
