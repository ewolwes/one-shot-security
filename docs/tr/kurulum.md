# Kurulum

**Türkçe** | [English](../en/install.md)

```bash
git clone --depth 1 --branch stable https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

![Kurulum soruları](../img/setup-tr.png)

## Sorular

| Parça | Ne sorulur | Standart |
|---|---|---|
| opengrep | Hangi kod hataları gösterilsin | hepsi |
| restic | Yedekler nereye yazılsın | boş |
| Kalkan (WAF) | Uygulamanın adresi, engelle veya izle, port, dakikada giriş denemesi, kural kanalı, sıkılık, vekil sunucu | engelle, 8080, 10, lts, 1 |
| Bot Kontrolü | Yerleşik veya Cloudflare Turnstile, hangi sayfalar, kaç dakika | yerleşik, giriş, 60 |
| Giriş Alanları | Kullanıcı adı ve parola uzunluğu, izin verilen karakterler | 3-64, 8-128 |
| fail2ban | Kaç yanlış denemede, ne kadar sürede, ne kadar yasak, hiç yasaklanmayacak adresler | 5, 10m, 10m |
| Kayıtlar | Kaç gün saklansın, sistem günlüğüne gitsin mi | 90, hayır |

Ana sayfada numara yazınca parça eklenir ve ayarları sorulur. Seçili bir parçanın numarasını yazarsanız ayarını değiştirir veya parçayı çıkarırsınız. Enter kurulumu başlatır. Kurulabilecek parçalar makinenize göre listelenir: kalkan için Docker, fail2ban için Debian veya Ubuntu gerekir.

Sonradan değiştirmek için: `./.oneshot/oneshot setup`. Menünün her satırı: [Menü](menu.md)

## Gereksinimler

| Sistem | Gerekenler |
|---|---|
| Linux (x64, ARM64) | `bash`, `git`, `curl`, `tar`, `bzip2` |
| macOS (Intel, Apple) | `git` |
| Windows 10 ve 11 | [Git for Windows](https://git-scm.com/download/win) |

Yaklaşık 300 MB boş yer gerekir.

## Sorusuz kurulum

```bash
./.oneshot/install.sh --yes
./.oneshot/install.sh --yes --without restic
SHIELD_BACKEND=http://localhost:3000 F2B_MAXRETRY=3 \
  ./.oneshot/install.sh --yes --with bot-check,login-guard,fail2ban,autoupdate
```

Birçok sunucuya aynı ayarla kurmak için [ayar şablonunu](ayarlar.md#şablonla-kurulum) doldurun. Bütün ayar adları: [Ayarlar](ayarlar.md)

## Projenizde ne değişir

- `.oneshot` klasörü eklenir, git bunu görmezden gelir.
- Gizli bilgi içeren commit'i durduran bir git kancası kurulur. Zaten kancanız varsa dokunulmaz.
- Yalnız fail2ban seçerseniz sistem paketi kurulur ve yönetici parolası istenir.

![Kurulum nasıl çalışır](../img/install-tr.png)

## Kaldırma

`./.oneshot/install.sh --uninstall` araçları, kancayı, kalkanı, fail2ban ayarını ve zamanlanmış görevi kaldırır. Sonra `.oneshot` klasörünü silebilirsiniz.

## Sorun giderme

| Mesaj | Çözüm |
|---|---|
| `SHA-256 tutmadi` | Dosya bozuk veya değiştirilmiş. Tekrar deneyin, sürerse [bildirin](../../SECURITY.md) |
| `indirilemedi` | İnternet veya vekil sunucu ayarınızı kontrol edin |
| Animasyon bozuk görünüyor | `ONESHOT_ANIMATION=0 ./.oneshot/install.sh` |
