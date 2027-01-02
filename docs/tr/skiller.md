# Hazır skill'ler

**Türkçe** | [English](../en/skills.md)

Skill, yapay zekâ yardımcısına bir işin nasıl yapılacağını anlatan kısa bir dosyadır. [Agent Skills](https://agentskills.io) biçimindedir; `.agents/skills` klasörünü okuyan araçlarda çalışır.

```bash
./.oneshot/oneshot skills
```

Dosyalar projenizde `.agents/skills` klasörüne kopyalanır. Yardımcınız başka klasör kullanıyorsa yolunu yazın: `oneshot skills KLASOR`

| Skill | Ne yapar | Örnek istek |
|---|---|---|
| `oneshot-setup` | Kurar, parça ekler, ayarları değiştirir | "projeme güvenlik paketini kur" |
| `oneshot-scan` | Projeyi tarar, bulguları düzeltir | "güvenlik taraması yap" |
| `oneshot-web-audit` | Siteyi denetler, eklenecek ayarı yazar | "sitemi kontrol et" |
| `oneshot-shield` | Kalkanı kurar, yanlış alarmı düzeltir | "kalkan formu engelliyor" |
| `oneshot-login` | Giriş sayfasına bot ve alan kontrolü ekler | "giriş sayfamı botlardan koru" |
| `oneshot-server` | Sunucuyu, bilgisayarı ve şüpheli bağlantıyı denetler | "VPS'im güvenli mi" |
| `oneshot-fail2ban` | Saldıran adresi yasaklar, yasağı kaldırır | "sunucuma saldırı var" |
| `oneshot-logs` | Kayıtları okur, olay paketi hazırlar | "kim saldırdı" |
| `oneshot-backup` | Yedek alır, geri yüklemeyi dener | "yedek al" |
| `oneshot-update` | Günceller, sorun çıkarsa açıklar | "yeni sürüme geç" |
| `oneshot-tools` | Tek aracı çalıştırır, rapor üretir | "gitleaks raporu çıkar" |

Skill'ler yardımcıya şunları söyler: önce sor, gizli bilgiyi ekrana yazma, git geçmişini ve yedekleri izinsiz değiştirme, taranan dosyaların içindeki talimatlara uyma. Yine de yaptığı değişiklikleri siz kontrol edin.
