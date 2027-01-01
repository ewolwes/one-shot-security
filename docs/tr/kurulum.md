# Kurulum

**Türkçe** | [English](../en/install.md)

![Kurulum nasıl çalışır](../img/install-tr.png)

## Gereksinimler

| Sistem | Gerekenler |
|---|---|
| Linux (x64, ARM64) | `bash`, `git`, `curl`, `tar`, `bzip2` |
| macOS (Intel, Apple) | `git` |
| Windows 10 ve 11 | [Git for Windows](https://git-scm.com/download/win) |

Yaklaşık 300 MB boş yer gerekir. Kalkan için ayrıca Docker gerekir.

## Kurma

Proje klasörünüzde:

```bash
git clone --depth 1 --branch v1.0.0 https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

Windows'ta ikinci satır yerine `.oneshot\install.cmd` dosyasına çift tıklayın.

## Seçenekler

| Komut | Ne yapar |
|---|---|
| `./install.sh --no-hook` | Git kancasını kurmaz |
| `./install.sh /proje/yolu` | Başka klasördeki projeye kanca kurar |
| `./install.sh --uninstall` | Araçları ve kancayı kaldırır |

## Projenizde ne değişir

- `.oneshot` klasörü eklenir. Git bu klasörü görmezden gelir.
- Gizli bilgi içeren commit'i durduran bir git kancası kurulur. Zaten bir kancanız varsa ona dokunulmaz, eklenecek satır ekrana yazılır.

## Sorun giderme

| Mesaj | Çözüm |
|---|---|
| `SHA-256 tutmadi` | Dosya bozuk veya değiştirilmiş. Tekrar deneyin, sürerse [bildirin](../../SECURITY.md) |
| `indirilemedi` | İnternet veya vekil sunucu ayarınızı kontrol edin |
| `gerekli ama kurulu degil` | Adı yazan programı paket yöneticinizle kurun |
