![One Shot Security](docs/img/banner-tr.png)

**Türkçe** | [English](README.en.md)

Projenize tek komutla kurulan, ücretsiz ve açık kaynak güvenlik paketi. Kodunuzu tarar, sitenizi denetler, uygulamanızın önüne kalkan koyar ve yedek alır.

## Hızlı başlangıç

Linux ve macOS'ta, proje klasörünüzde:

```bash
git clone --depth 1 https://github.com/ewolwe-hermes/one-shot-security.git .oneshot
./.oneshot/install.sh
./.oneshot/oneshot scan .
```

Windows'ta [Git for Windows](https://git-scm.com/download/win) kurulu olmalı. Aynı `git clone` komutunu çalıştırın, sonra `.oneshot` klasöründeki `install.cmd` dosyasına çift tıklayın.

Yönetici izni gerekmez. Her şey `.oneshot` klasöründe durur. Ayrıntı: [Kurulum](docs/tr/kurulum.md)

## Ne yapar

![Komutlar ve görevleri](docs/img/commands-tr.png)

Örnek tarama özeti:

```text
OZET
  [TEMIZ]  Dosyalarda gizli bilgi
  [TEMIZ]  Git gecmisinde gizli bilgi
  [ATLANDI] Acikli veya zararli paket
  [BULGU]  Kod hatalari
```

Bir araç çalışmazsa sonuç "temiz" sayılmaz, `[HATA]` yazılır.

## Hangi saldırıya karşı ne var

![24 saldırı ve karşılayan komutlar](docs/img/map-tr.png)

> [!IMPORTANT]
> Hiçbir paket bir projeyi saldırılamaz yapmaz. Bu paket riski azaltır. Her saldırı için kalan risk: [Saldırı tablosu](docs/tr/saldirilar.md)

## Araçlar

| Araç | Sürüm | İşi | Resmî depo | Lisans |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Kodda enjeksiyon, XSS ve oturum hatası arar | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Dosyalarda ve git geçmişinde parola ve anahtar arar | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Açıklı ve zararlı paketleri bulur | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Şifreli yedek alır ve doğrular | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS | Canlıda saldırı isteklerini süzer, hız sınırlar | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |

İlk dördü kurulumla iner. Beşincisi bir Docker imajıdır ve yalnız `oneshot shield` komutuyla iner. Nasıl seçildikleri: [Plan ve araç seçimi](docs/tr/plan.md)

## Kurulum neden güvenli

![Kurulum nasıl çalışır](docs/img/install-tr.png)

## Belgeler

| Belge | İçerik |
|---|---|
| [Kurulum](docs/tr/kurulum.md) | Gereksinimler, seçenekler, kaldırma |
| [Kullanım](docs/tr/kullanim.md) | Komutlar, çıkış kodları, GitHub'da otomatik tarama |
| [Kalkan](docs/tr/kalkan.md) | WAF ayarları ve canlıya alma |
| [Saldırı tablosu](docs/tr/saldirilar.md) | 24 saldırı, yapılan iş, kalan risk |
| [Kontrol listesi](docs/tr/kontrol-listesi.md) | Programla çözülmeyen saldırılar |
| [Plan ve araç seçimi](docs/tr/plan.md) | Araçlar, doğrulama, sürüm güncelleme |

## Test durumu

| Parça | Durum |
|---|---|
| Linux x64: kurulum, tarama, git kancası, yedek | 31 testin 31'i geçti (1 Ocak 2027) |
| Linux ARM, macOS, Windows | Testi yazıldı, henüz çalıştırılmadı |
| Kalkan: engelleme, hız sınırı, çerezler | 21 testin 21'i geçti (aynı imaj ve ayarlar, Linux x64, Docker'sız) |
| Kalkan: Docker ile başlatma | Henüz çalıştırılmadı. Canlıda kullanmayın |

Testleri kendiniz çalıştırabilirsiniz: `tests/run.sh` ve `tests/shield.sh`.

## Katkı ve lisans

Güvenlik açığı bildirimi: [SECURITY.md](SECURITY.md). Lisans: [MIT](LICENSE). Araçlar kendi lisanslarıyla iner.
