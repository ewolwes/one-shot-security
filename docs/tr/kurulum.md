# Kurulum

**Türkçe** | [English](../en/install.md)

```bash
git clone --depth 1 --branch v1.1.1 https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

![Kurulum soruları](../img/setup-tr.png)

## Sorular

| Parça | Ne sorulur | Standart |
|---|---|---|
| opengrep | Hangi kod hataları gösterilsin | hepsi |
| restic | Yedekler nereye yazılsın | boş |
| shield | Uygulamanın adresi, engelle veya izle, port, dakikada giriş denemesi, kural kanalı, sıkılık, vekil sunucu | engelle, 8080, 10, lts, 1 |
| fail2ban | Kaç yanlış denemede, ne kadar sürede, ne kadar yasak, hiç yasaklanmayacak adresler | 5, 10m, 10m |
| Kayıtlar | Kaç gün saklansın, sistem günlüğüne gitsin mi | 90, hayır |

Her bölüm önce standart ayarları gösterir. Uygunsa Enter yeterlidir. Kurulabilecek parçalar makinenize göre listelenir: kalkan için Docker, fail2ban için Debian veya Ubuntu gerekir.

Sonradan değiştirmek için: `./.oneshot/oneshot setup`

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
  ./.oneshot/install.sh --yes --with shield,fail2ban,autoupdate
```

Bütün ayar adları: `./.oneshot/oneshot help setup`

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
