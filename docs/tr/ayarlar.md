# Ayarlar

**Türkçe** | [English](../en/settings.md)

Bütün ayarlar tek dosyada durur: `.oneshot/settings.conf`. Güncelleme bu dosyayı korur, git görmezden gelir, yalnız kuran kullanıcı okuyabilir.

| Nasıl değiştirilir | Ne zaman |
|---|---|
| `./.oneshot/oneshot setup` | En kolayı: [menüden](menu.md) sorularla |
| Komutun başına yazarak: `F2B_MAXRETRY=3 ./.oneshot/oneshot fail2ban on` | Tek ayar. Sonra hatırlanır |
| Şablonu doldurarak | Aynı ayarı birçok sunucuya kurarken |

## Şablonla kurulum

[settings.example.conf](../../settings.example.conf) içinde bütün ayarlar standart değerleriyle hazırdır.

```bash
cp .oneshot/settings.example.conf .oneshot/settings.conf
chmod 600 .oneshot/settings.conf
nano .oneshot/settings.conf
./.oneshot/install.sh --yes
```

- Her satır `AD=değer` biçimindedir; eşittir işaretinin yanında boşluk veya tırnak olmaz.
- Boş bırakılan ayar standart değeri alır. Dosyadaki geçersiz değer de yok sayılır.
- Değişiklikten sonra çalışan parçayı yenileyin: kalkan için `oneshot shield restart`, yasaklar için `oneshot fail2ban on`, zamanlanmış denetim için `oneshot server on`, geçit için `oneshot gateway on`.

## Genel

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `ONESHOT_LANG` | - | `tr`, `en` | Ekran dili. Boşsa sistemin dili |
| `ONESHOT_COMPONENTS` | `opengrep,gitleaks,osv-scanner,restic` | Parça adları, virgülle | Kurulu parçalar. Git projesinde kurulum `hook` da ekler |
| `ONESHOT_LOG_DAYS` | `90` | 1-9999 | Komut kayıtları kaç gün saklansın |
| `ONESHOT_SYSLOG` | `no` | `yes`, `no` | Olaylar sistem günlüğüne de yazılsın mı |
| `SCAN_LEVEL` | `all` | `all`, `error` | `error`: yalnız kesin görünen kod hataları |
| `BACKUP_TARGET` | - | Klasör veya restic adresi | Yedeklerin yazılacağı yer |

## Kalkan

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `SHIELD_BACKEND` | - | `http://localhost:3000` | Uygulamanızın adresi. Kalkan için gerekli |
| `SHIELD_NETWORK` | - | Docker ağ adı | Uygulama Docker'daysa onun ağı |
| `SHIELD_CHANNEL` | `lts` | `lts`, `current` | `current`: yeni saldırı kuralları da gelir |
| `SHIELD_MODE` | `On` | `On`, `DetectionOnly` | `DetectionOnly`: yalnız kaydeder, engellemez |
| `SHIELD_BIND` | `127.0.0.1` | IP | Kalkanın dinlediği adres |
| `SHIELD_PORT` | `8080` | 1-65535 | Ziyaretçinin geldiği port |
| `SHIELD_PARANOIA` | `1` | 1-4 | Kural sıkılığı. Yükseldikçe yanlış alarm artar |
| `SHIELD_LOGIN_RATE` | `10` | 1-9999 | Bir adresin dakikadaki giriş denemesi |
| `SHIELD_LOGIN_PATHS` | `login,signin,sign-in,logon,signup,register,giris` | Virgülle | Giriş ve kayıt sayfasının adresinde geçen kelimeler |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | IP, virgülle | Öndeki HTTPS vekilinin adresi |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | Başlık adı | Vekilin ziyaretçi adresini yazdığı başlık |

## Bot Kontrolü

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `CHECK_SCOPE` | `login` | `login`, `all` | `all`: bütün sayfalar |
| `CHECK_MINUTES` | `60` | 1-9999 | Geçen ziyaretçi kaç dakika yeniden sorulmaz |
| `CHECK_SKIP` | - | `/api/,/webhook` | Hiç kontrol edilmeyen adresler |
| `TURNSTILE_SITEKEY` | - | Cloudflare | Site Key. Boşsa yerleşik kontrol çalışır |
| `TURNSTILE_SECRET` | - | Cloudflare | Secret Key. Gizlidir, git'e veya sohbete yazmayın |

## Giriş Alanları

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `LOGIN_USER_LENGTH` | `3-64` | en az-en çok | Kullanıcı adı uzunluğu |
| `LOGIN_USER_CHARS` | `ascii` | `ascii`, `any` | `ascii`: harf, rakam ve `. _ @ + -` |
| `LOGIN_PASS_LENGTH` | `8-128` | en az-en çok | Parola uzunluğu |

## fail2ban

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `F2B_MAXRETRY` | `5` | 1-99 | Kaç yanlış SSH denemesinde yasaklansın |
| `F2B_FINDTIME` | `10m` | `10m`, `1h`, `1d` | Denemeler ne kadar sürede sayılsın |
| `F2B_BANTIME` | `10m` | `10m`, `1h`, `1d` | İlk yasak. Tekrarlayanda uzar, en çok 1 hafta |
| `F2B_ALLOW` | - | IP, virgülle | Hiç yasaklanmayacak adresler |
| `F2B_WEB` | `no` | `yes`, `no` | Kalkana saldıranlar da yasaklansın mı |

## Denetimler

| Ayar | Standart | Değerler | Anlamı |
|---|---|---|---|
| `SERVER_SCHEDULE` | `off` | `off`, `daily`, `weekly` | Sunucu denetimi kendiliğinden çalışsın mı. Hafta: pazartesi |
| `SERVER_TIME` | `07:00` | `SS:DD` | Denetimin saati, sunucunun saatiyle |
| `SERVER_PORTS` | - | `25,587` | Dışarıya bilerek açılan portlar, eksik sayılmaz |
| `SERVER_SKIP` | - | `ssh`, `network`, `updates`, `system` | Bakılmayacak bölümler, virgülle |
| `GATEWAY_MINUTES` | `5` | `1`, `2`, `5`, `10`, `15`, `30` | Ağ geçidi kaç dakikada bir denetlensin |
| `DEVICE_SKIP` | - | `wifi`, `disk`, `lock`, `startup` | Bilgisayar denetiminde bakılmayacak bölümler |
| `LINK_ONLINE` | `yes` | `yes`, `no` | `no`: resmî listeye sorulmaz, dışarıya hiçbir şey gitmez |
| `LINK_BLOCK` | - | `sahte-banka.com,kotu.net` | Her zaman tehlikeli sayılacak siteler |
