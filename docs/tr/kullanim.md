# Kullanım

**Türkçe** | [English](../en/usage.md)

![Komutlar](../img/commands-tr.png)

Her komut `./.oneshot/oneshot` ile başlar, Windows'ta `.oneshot\oneshot.cmd` ile.

| Komut | Ne yapar |
|---|---|
| **Tarama** | |
| `scan [klasör]` | Kod hatası, açıklı paket ve gizli bilgi arar |
| `web https://example.com [alan-adı]` | HTTPS, başlık, çerez, e-posta ve DNS ayarlarını denetler |
| `server` | [VPS denetimi](sunucu-denetimi.md): SSH, güvenlik duvarı, portlar, güncelleme, değiştirilmiş dosyalar |
| `server on` | Denetimi zamanlar. `status` ve `off` da olur |
| `device` | Sunucuya bağlandığınız bilgisayarı denetler |
| `link "https://..."` | Şüpheli bağlantıyı açmadan zararlı adres listesinde arar |
| `password` | Parola bilinen sızıntılarda var mı bakar |
| **[Kalkan](kalkan.md)** | |
| `shield http://localhost:3000` | Uygulamanın önüne kalkan koyar |
| `shield test` | Kalkan çalışıyor ve engelliyor mu |
| `shield status` | Kapsayıcıların durumu |
| `shield logs [satır]` | Kapsayıcı çıktısı |
| `shield restart` | Yeni ayarla yeniden başlatır |
| `shield stop` | Durdurur |
| **[fail2ban](fail2ban.md)** | |
| `fail2ban on [adres]` | Yasaklamayı açar, yazılan adresi izinli yapar |
| `fail2ban test` | Yasak gerçekten işliyor mu |
| `fail2ban status` | Kimler yasaklı |
| `fail2ban unban ADRES` | Yasağı kaldırır |
| `fail2ban off` | Bu paketin ayarını kaldırır |
| **[Ağ geçidi](sunucu-denetimi.md#ağ-geçidi-uyarısı)** | |
| `gateway on` | Geçidin donanım adresi değişirse haber verir. `status` ve `off` da olur |
| **Yedek** | |
| `backup [HEDEF] [klasör]` | Şifreli yedek alır ve doğrular |
| `restore HEDEF KLASÖR` | Son yedeği boş bir klasöre açar |
| **[Kayıtlar](kayitlar.md)** | |
| `logs` | Son işlemler |
| `logs report` | Engellenen ve yasaklanan adresler |
| `logs scan` | Son taramanın çıktısı. `web`, `server`, `device`, `backup`, `restore`, `update`, `verify`, `autoupdate` da olur |
| `logs shield` | Kalkanın son kayıtları. `fail2ban` da olur |
| `logs export olay.tar.gz` | Kayıtları SHA-256 özetiyle paketler |
| **Bakım** | |
| `setup` | [Menüyü](menu.md) açar |
| `update` | [Yeni sürüme geçer](guncelleme.md). `--check` yalnız bakar, `--yes` sormaz |
| `autoupdate on` | Her gece günceller. `status` ve `off` da olur |
| `verify` | Kurulu araçlar değişmiş mi bakar |
| `tool gitleaks dir .` | Bir aracı doğrudan çalıştırır: `opengrep`, `gitleaks`, `osv-scanner`, `restic` |
| `skills [klasör]` | [Hazır skill'leri](skiller.md) kopyalar |
| `version` | Sürümü gösterir |
| `help [komut]` | Kısa, örnekli yardım |

> [!WARNING]
> `web` komutunu yalnız kendi sitenizde kullanın. Yedek parolasını kaybederseniz yedek açılamaz.

## Dil

Kurulumda seçtiğiniz dil kullanılır. Tek komut için: `ONESHOT_LANG=en ./.oneshot/oneshot scan .`

## Çıkış kodları

| Kod | Anlamı |
|---|---|
| 0 | Temiz veya tamam |
| 1 | Bulgu veya eksik var. `update --check` için: yeni sürüm var |
| 2 | Komut veya bir araç çalışmadı, sonuç eksik |

## Yanlış alarm

Bulguyu kontrol edin. Gerçekten yanlışsa o satıra yorum ekleyin: gizli bilgi için `gitleaks:allow`, kod hatası için `nosemgrep`.

## GitHub'da otomatik tarama

[project-ci.yml](../project-ci.yml) dosyasını projenizde `.github/workflows/security.yml` adıyla kaydedin.

## Hangi bilgi dışarı gider

- `scan`: paket adları ve sürümleri osv.dev ile deps.dev servislerine sorulur. Kodunuz gönderilmez.
- `password`: parola özetinin yalnız ilk 5 karakteri Have I Been Pwned servisine gider.
- `web`: alan adınız Cloudflare DNS servisine sorulur.

## Sınırlar

Kod kuralları Python, JavaScript, TypeScript, PHP, C# ve Java içindir. Sık görülen kalıpları yakalar, tam bir denetimin yerini tutmaz. Söz dizimi bozuk dosyalar atlanır.
