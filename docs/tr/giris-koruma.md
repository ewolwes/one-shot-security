# Giriş koruması

**Türkçe** | [English](../en/login-protection.md)

![Giriş isteği hangi kontrollerden geçer](../img/login-tr.png)

İki parçadır ve [kalkanın](kalkan.md) içinde çalışır. Uygulamanızın kodunu değiştirmeniz gerekmez.

```bash
./.oneshot/oneshot setup        # Bot Kontrolü ve Giriş Alanları'nı seçin
./.oneshot/oneshot shield test
```

## Bot Kontrolü

Ziyaretçi giriş sayfasını açınca kısa bir kontrol görür, sonra 60 dakika yeniden sorulmaz. Kontrolü geçmeyen giriş isteği uygulamanıza ulaşmaz.

| Yöntem | Hesap | Neyi durdurur |
|---|---|---|
| Yerleşik (standart) | Gerekmez | JavaScript çalıştırmayan basit botlar |
| Cloudflare Turnstile | Ücretsiz Cloudflare hesabı | Tarayıcı taklidi yapan botların çoğu |

### Cloudflare Turnstile kurulumu

1. [Cloudflare paneli](https://dash.cloudflare.com/?to=/:account/turnstile) içinde Turnstile'ı açın ve **Add widget** deyin.
2. Alan adınızı ekleyin. Sitenizin Cloudflare arkasında olması gerekmez.
3. Site Key ve Secret Key değerlerini kurulum sorusuna yazın.

![Bot Kontrolü soruları](../img/setup-bot-tr.png)

Secret Key yazarken görünmez, yalnız `.oneshot/settings.conf` ve `.oneshot/shield/run/` içinde durur. Git bu klasörü görmezden gelir.

| Ayar | Standart | Anlamı |
|---|---|---|
| `CHECK_SCOPE` | `login` | `all`: bütün sayfalar |
| `CHECK_MINUTES` | `60` | Geçen ziyaretçi kaç dakika yeniden sorulmaz |
| `CHECK_SKIP` | - | Hiç kontrol edilmeyen adresler: `/api/,/webhook` |
| `SHIELD_LOGIN_PATHS` | `login,signin,sign-in,logon,signup,register,giris` | Giriş ve kayıt sayfasının adresinde geçen kelimeler |

> [!WARNING]
> `CHECK_SCOPE=all` arama motorlarını, mobil uygulamaları ve API istemcilerini de durdurur. Onların adreslerini `CHECK_SKIP` ile ayırın.

## Giriş Alanları

Giriş ve kayıt isteğindeki kullanıcı adı ve parola uygulamaya ulaşmadan denetlenir. Uymayan istek 422 koduyla ve açıklamalı bir sayfayla döner.

| Ayar | Standart | Anlamı |
|---|---|---|
| `LOGIN_USER_LENGTH` | `3-64` | Kullanıcı adının en az ve en çok uzunluğu |
| `LOGIN_USER_CHARS` | `ascii` | Harf, rakam ve `. _ @ + -`. `any`: bütün harfler ve boşluk |
| `LOGIN_PASS_LENGTH` | `8-128` | Parolanın en az ve en çok uzunluğu. Karakter türü sınırlanmaz |

- Alanlar adından tanınır: `username`, `user`, `login`, `email`, `kullanici_adi`, `password`, `pwd`, `parola`, `sifre` gibi. JSON da denetlenir.
- Reddedilen parola kayıtlara yazılmaz.
- 8 karakterden kısa parolalı eski üyeleriniz varsa alt sınırı düşürün, yoksa giremezler.

## Uygulamanızda da yapın

Kalkan ilk kapıdır, tek kapı değildir.

- Parolayı Argon2id veya bcrypt ile saklayın.
- Yanlış denemede "Kullanıcı adı veya parola hatalı" deyin, hangisinin yanlış olduğunu söylemeyin.
- İki adımlı giriş ekleyin.
- Aynı uzunluk denetimini sunucu kodunda da yapın.

## Bilinen sınırlar

- Hiçbir bot kontrolü bütün botları durdurmaz.
- JavaScript kapalıysa ziyaretçi kontrolü geçemez.
- Site HTTPS ile açılmalı (`localhost` hariç), yoksa geçiş çerezi kaydedilmez.
- Geçiş, ziyaretçinin adresine bağlıdır. Ağ değiştiren telefon yeniden kontrol edilir; o sırada gönderilen form yeniden doldurulur.
- Öndeki vekilin adresi `SHIELD_TRUSTED_PROXY` ile girilmeli.
- `SHIELD_MODE=DetectionOnly` iken ikisi de engellemez.
- Cloudflare'e ulaşılamazsa Turnstile kontrolü geçit vermez.
