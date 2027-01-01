# Güncelleme

**Türkçe** | [English](../en/updates.md)

![Yeni kural ve sürümler size nasıl ulaşır](../img/update-tr.png)

| Ne istiyorsunuz | Komut |
|---|---|
| Yeni sürüm var mı | `./.oneshot/oneshot update --check` |
| Güncelle | `./.oneshot/oneshot update` |
| Her gece kendiliğinden | `./.oneshot/oneshot autoupdate on` |
| Ne zaman güncellendi | `./.oneshot/oneshot logs update` |

Araçlar ve kalkanın kuralları birlikte yenilenir. Özet tutmazsa, araç açılmazsa veya kalkan örnek saldırıyı engellemezse eski sürüme kendisi döner. Ayarlarınız ve `shield/custom/` korunur. fail2ban'i işletim sistemi günceller.

Otomatik güncelleme varsayılan olarak kapalıdır: rahatlık sağlar ama bu deponun yeni sürümlerine sormadan güvenmek demektir.

## ModSecurity ve OWASP CRS yeni saldırıları nasıl öğrenir

| Kanal | Ne gelir | Kimin için |
|---|---|---|
| `lts` (standart) | Açık ve atlatma düzeltmeleri, üç ayda bir; acil olan hemen | Çoğu site |
| `current` | Bunlara ek olarak yeni saldırı kuralları | Kayıtları izleyebilenler |

Kanal değiştirme: `SHIELD_CHANNEL=current ./.oneshot/oneshot shield restart`. CRS 4.25 LTS, yayıncısına göre [2027'nin üçüncü çeyreğine kadar](https://coreruleset.org/20260321/announcing-crs-v4-25-lts/) destekleniyor; o tarihten önce bu depo yeni LTS'ye geçmelidir.

Bu depo her salı yeni sürümleri arar. En az 7 gün beklemiş olanları bütün testlerden geçirir ve bir insan onaylayınca yayımlar. Bekleme, ele geçirilmiş sürümlerin çoğunun ilk günlerde fark edilmesi içindir.

## Yeni bir açık çıktı, düzeltme henüz yok

1. Açığın olduğu sayfayı geçici olarak kapatın. `.oneshot/shield/custom/rules-before.conf` dosyasına:

```
SecRule REQUEST_URI "@beginsWith /eski-eklenti/" "id:10001,phase:1,deny,status:403,log,msg:Gecici-koruma"
```

2. `./.oneshot/oneshot shield restart`, sonra `shield test`.
3. Uygulamanın düzeltmesi çıkınca kurun ve geçici kuralı silin.

WAF zaman kazandırır, açığı kapatmaz.

## Depo bakımı (geliştiriciler için)

- `.github/workflows/guncelle.yml` sürüm arar, test eder, birleştirme isteği açar. Çalışması için depo ayarlarında **Actions > General > Allow GitHub Actions to create and approve pull requests** açık olmalı.
- Acil güvenlik düzeltmesinde iş akışını elle başlatıp `min_age` değerini `0` yapın.
- `VERSION` değişip testler geçince sürüm kendiliğinden yayımlanır.
