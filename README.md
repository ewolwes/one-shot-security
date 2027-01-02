![One Shot Security](docs/img/banner-tr.png)

**Türkçe** | [English](README.en.md)

[Hızlı başlangıç](#hızlı-başlangıç) · [Menü](docs/tr/menu.md) · [Komutlar](docs/tr/kullanim.md) · [Ayarlar](docs/tr/ayarlar.md) · [Saldırı tablosu](docs/tr/saldirilar.md) · [Belgeler](#belgeler)

Projenize tek komutla kurulan, ücretsiz ve açık kaynak güvenlik paketi. Kodunuzu tarar, sitenizi denetler, canlı saldırıları süzer, saldıran adresi yasaklar, yedek alır ve kendini günceller.

## Hızlı başlangıç

Proje klasörünüzde:

```bash
git clone --depth 1 --branch stable https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

Windows'ta [Git for Windows](https://git-scm.com/download/win) kurulu olmalı. İkinci satır yerine `.oneshot` klasöründeki `install.cmd` dosyasına çift tıklayın.

Kurulum dilinizi sorar, neyi kuracağınızı seçtirir ve yalnız gerekli ayarları sorar. Her soruda Enter, standart değeri bırakır.

![Kurulum](docs/img/install-demo-tr.svg)

## Ne zaman, neyi koruyor

![Genel bakış](docs/img/overview-tr.png)

> [!IMPORTANT]
> Hiçbir paket bir projeyi saldırılamaz yapmaz. Bu paket riski azaltır. Her saldırı için kalan risk: [Saldırı tablosu](docs/tr/saldirilar.md)

## Komutlar

![Komutlar](docs/img/commands-tr.png)

```bash
./.oneshot/oneshot scan .                         # kodu, paketleri, gizli bilgileri tara
./.oneshot/oneshot web https://siteniz.com        # site ayarlarını denetle
./.oneshot/oneshot shield http://localhost:3000   # SQL Injection ve XSS'e karşı kalkan
./.oneshot/oneshot server                         # sunucuyu (VPS) denetle
./.oneshot/oneshot fail2ban on                    # saldıran adresi yasakla
./.oneshot/oneshot logs report                    # kim engellendi
./.oneshot/oneshot help                           # kısa, örnekli yardım
```

Windows'ta `./.oneshot/oneshot` yerine `.oneshot\oneshot.cmd` yazın.

## Kurulum ana sayfası

![Ana sayfa](docs/img/setup-tr.png)

Numara yazınca parça eklenir, ayarlanır veya çıkarılır. Her satırın anlatımı: [Menü](docs/tr/menu.md). Hazır ayar şablonu: [settings.example.conf](settings.example.conf)

## Giriş sayfası koruması

![Giriş koruması](docs/img/login-tr.png)

## Hangi saldırıya karşı ne var

![25 saldırı](docs/img/map-tr.png)

## Araçlar ve sürümler

| Araç | Sürüm | İşi | Resmî depo | Lisans |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Kodda enjeksiyon, XSS ve oturum hatası arar | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Dosyalarda ve git geçmişinde parola ve anahtar arar | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Açıklı ve zararlı paketleri bulur | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Şifreli yedek alır ve doğrular | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS, 4.32.0 | Canlıda saldırı isteklerini süzer, hız sınırlar | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |
| fail2ban | Debian / Ubuntu paketi | Saldıran adresi yasaklar (SSH ve web) | [fail2ban/fail2ban](https://github.com/fail2ban/fail2ban) | GPL-2.0 |

Hepsi yayıncının kendi kaynağından iner. SHA-256 özeti tutmayan araç kurulmaz. fail2ban, dağıtımınızın test edilmiş sistem paketidir.

## Örnek güvenli sistem

![Güvenli sistem](docs/img/secure-tr.png)

Ayrı Docker ağları, kapalı portlar ve sunucu ayarları için adım adım anlatım: [Güvenli sistem rehberi](docs/tr/guvenli-sistem.md). Çalışan örnek: [examples/secure-stack](examples/secure-stack/compose.yaml)

## Belgeler

| Belge | İçerik |
|---|---|
| [Kurulum](docs/tr/kurulum.md) | Sorular, sorusuz kurulum, kaldırma |
| [Menü](docs/tr/menu.md) | Kurulum ana sayfası, tuşlar, her satırda ne sorulur |
| [Ayarlar](docs/tr/ayarlar.md) | Bütün ayarlar, standart değerler, hazır şablon |
| [Kullanım](docs/tr/kullanim.md) | Bütün komutlar ve çıkış kodları |
| [Güvenli sistem rehberi](docs/tr/guvenli-sistem.md) | Docker ağları, sunucu, OWASP Top 10: adım adım |
| [Kalkan](docs/tr/kalkan.md) | WAF ayarları, yanlış alarm, kendi kurallarınız |
| [Giriş koruması](docs/tr/giris-koruma.md) | Bot kontrolü, Cloudflare Turnstile, kullanıcı adı ve parola denetimi |
| [Sunucu denetimi](docs/tr/sunucu-denetimi.md) | VPS, yönetici bilgisayarı, ağ geçidi, şüpheli bağlantı |
| [Ekip yönergesi](docs/tr/ekip-yonergesi.md) | Yazdırılıp imzalatılan tek sayfa |
| [fail2ban](docs/tr/fail2ban.md) | Yasak ayarları, dışarıda kalırsanız |
| [Kayıtlar](docs/tr/kayitlar.md) | Her araç için kayıt yöntemi, olay anında yapılacaklar |
| [Güncelleme](docs/tr/guncelleme.md) | Araçlar, WAF kuralları, yeni saldırı çıkınca |
| [Hazır skill'ler](docs/tr/skiller.md) | Yapay zekâ yardımcınıza iş yaptırma |
| [Saldırı tablosu](docs/tr/saldirilar.md) | 25 saldırı, yapılan iş, kalan risk |
| [Kontrol listesi](docs/tr/kontrol-listesi.md) | Programın tek başına çözemediği saldırılar |
| [Araç seçimi](docs/tr/plan.md) | Sürümler, doğrulama, testler |

## Test durumu

Her kod değişikliğinde ve her pazartesi GitHub Actions'ta çalışır:

| Test | Ortam |
|---|---|
| Kurulum, tarama, kayıt, yedek, güncelleme, sorular | Linux x64, Linux ARM, macOS Intel, macOS Apple, Windows |
| Kalkan: gerçek saldırı istekleri, hız, geri alma, örnek Docker ağları | Docker, Linux |
| fail2ban: gerçek SSH saldırısı, kilitlenme, sahte kayıt; sunucu denetimi: bilerek zayıf bırakılan sunucu | Debian 12, Debian 13, Ubuntu 24.04 |
| Yayıncı özetleri, imzalar, ClamAV virüs taraması | Linux |

## Katkı ve lisans

Güvenlik açığı bildirimi: [SECURITY.md](SECURITY.md). Değişiklikler: [CHANGELOG.md](CHANGELOG.md). Lisans: [MIT](LICENSE). Araçlar kendi lisanslarıyla iner.
