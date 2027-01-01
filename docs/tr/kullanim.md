# Kullanım

**Türkçe** | [English](../en/usage.md)

![Komutlar](../img/commands-tr.png)

Her komut `./.oneshot/oneshot` ile başlar, Windows'ta `.oneshot\oneshot.cmd` ile.

| Komut | Ne yapar |
|---|---|
| `scan .` | Kod hatası, açıklı paket ve gizli bilgi arar |
| `web https://example.com` | HTTPS, başlık, çerez, e-posta ve DNS ayarlarını denetler |
| `password` | Parola bilinen sızıntılarda var mı bakar |
| `shield http://localhost:3000` | Uygulamanın önüne [kalkan](kalkan.md) koyar |
| `shield test` | Kalkan çalışıyor ve engelliyor mu |
| `fail2ban on` | [Saldıran adresi yasaklar](fail2ban.md) |
| `backup /mnt/disk/yedek .` | Şifreli yedek alır ve doğrular |
| `restore /mnt/disk/yedek geri` | Son yedeği boş bir klasöre açar |
| `setup` | Ayarları sorularla değiştirir |
| `logs report` | [Kim engellendi](kayitlar.md) |
| `update` | [Yeni sürüme geçer](guncelleme.md) |
| `verify` | Kurulu araçlar değişmiş mi bakar |
| `tool gitleaks dir .` | Bir aracı doğrudan çalıştırır |
| `help scan` | Kısa, örnekli yardım |

> [!WARNING]
> `web` komutunu yalnız kendi sitenizde kullanın. Yedek parolasını kaybederseniz yedek açılamaz.

## Dil

Kurulumda seçtiğiniz dil kullanılır. Tek komut için: `ONESHOT_LANG=en ./.oneshot/oneshot scan .`

## Çıkış kodları

| Kod | Anlamı |
|---|---|
| 0 | Temiz veya tamam |
| 1 | Bulgu var |
| 2 | Bir araç çalışmadı, sonuç eksik |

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
