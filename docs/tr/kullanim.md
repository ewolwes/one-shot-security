# Kullanım

**Türkçe** | [English](../en/usage.md)

![Komutlar ve görevleri](../img/commands-tr.png)

Windows'ta `./.oneshot/oneshot` yerine `.oneshot\oneshot.cmd` yazın.

| Komut | Ne yapar |
|---|---|
| `./.oneshot/oneshot scan .` | Kod hatası, açıklı paket ve gizli bilgi arar |
| `./.oneshot/oneshot web https://siteniz.com` | HTTPS, başlık, çerez, e-posta ve DNS ayarlarını denetler |
| `./.oneshot/oneshot shield http://localhost:3000` | Uygulamanın önüne [kalkan](kalkan.md) koyar |
| `./.oneshot/oneshot shield stop` | Kalkanı durdurur |
| `./.oneshot/oneshot backup /mnt/disk/yedek .` | Şifreli yedek alır ve doğrular |
| `./.oneshot/oneshot restore /mnt/disk/yedek geri` | Son yedeği boş bir klasöre açar |
| `./.oneshot/oneshot password` | Parola bilinen sızıntılarda var mı bakar |
| `./.oneshot/oneshot verify` | Kurulu araçlar değişmiş mi bakar |

> [!WARNING]
> `web` komutunu yalnız kendi sitenizde kullanın. Yedek parolasını kaybederseniz yedek açılamaz.

## Çıkış kodları

| Kod | Anlamı |
|---|---|
| 0 | Temiz |
| 1 | Bulgu var |
| 2 | Bir araç çalışmadı, sonuç eksik |

## GitHub'da otomatik tarama

[project-ci.yml](../project-ci.yml) dosyasını projenizde `.github/workflows/security.yml` adıyla kaydedin.

## Hangi bilgi dışarı gider

- `scan`: paket adları ve sürümleri osv.dev ile deps.dev servislerine sorulur. Kodunuz gönderilmez.
- `password`: parola özetinin yalnız ilk 5 karakteri Have I Been Pwned servisine gider.
- `web`: alan adınız Cloudflare DNS servisine sorulur.

## Sınırlar

Kod kuralları Python, JavaScript, TypeScript, PHP, C# ve Java içindir. Sık görülen kalıpları yakalar, tam bir denetimin yerini tutmaz. Söz dizimi bozuk dosyalar atlanır.
