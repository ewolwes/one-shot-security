# Sunucu (VPS) denetimi

**Türkçe** | [English](../en/server-check.md)

Kiralık sunucuda Wi-Fi, USB veya kapı yoktur, ama parolası denenen bir SSH, açık unutulan portlar ve sunucuya bağlandığınız bir bilgisayar vardır. Bu komutlar onlara bakar.

```bash
./.oneshot/oneshot server
```

Yalnız okur, hiçbir ayarı değiştirmez. Okuyabilmek için yönetici izni ister.

| Bölüm | Neye bakar | Eksikse ne yapmalı |
|---|---|---|
| SSH | Parolayla giriş, root girişi | Önce anahtarla girişi deneyin, sonra `PasswordAuthentication no` |
| Ağ | Güvenlik duvarı, dışarıya açık portlar, yasaklama | Veritabanını `127.0.0.1` adresine bağlayın. `oneshot fail2ban on` |
| Güncelleme | Otomatik güvenlik güncellemesi, bekleyen yeniden başlatma | `apt install unattended-upgrades` |
| Parola çalan değişiklikler | SSH, PAM ve sudo dosyaları paketteki hâliyle aynı mı, `ld.so.preload`, program çalıştıran PAM ayarı | Siz değiştirmediyseniz sunucuyu ele geçirilmiş sayın: ağdan ayırın, temiz kurulum yapın, parolaları ve anahtarları yenileyin |
| Hesaplar | Root yetkili veya parolasız hesap, SSH anahtarları, son 7 günde değişen görevler | Tanımadığınız anahtarı ve görevi silin |

Çıkış kodu 0 tamam, 1 eksik var demektir. Her sabah çalıştırmak için crontab satırı: `0 7 * * * /proje/.oneshot/oneshot server`

## Ağ geçidi uyarısı

```bash
./.oneshot/oneshot gateway on
./.oneshot/oneshot gateway status
```

Geçidin donanım adresini (MAC) 5 dakikada bir denetler. Değişirse `oneshot logs` çıktısına ve sistem günlüğüne yazar. ARP Spoofing'i engellemez, haber verir. Sağlayıcının bakımı da adresi değiştirebilir, önce ona sorun.

## Yönetici bilgisayarı

```bash
./.oneshot/oneshot device
```

Sunucuya bağlandığınız bilgisayarda çalıştırın. Şifresiz Wi-Fi ağına kendiliğinden bağlanma, disk şifreleme, ekran kilidi ve kendiliğinden başlayan programlara bakar. Linux, macOS ve Windows.

## Şüpheli bağlantı

```bash
./.oneshot/oneshot link "https://ornek-kargo.example/takip"
```

SMS veya e-postayla gelen bağlantıyı açmadan, [T.C. Siber Güvenlik Başkanlığı](https://siberguvenlik.gov.tr) listesinde arar. O sunucuya yalnız site adı gider, bağlantının tamamı gitmez.

## Bilinen sınırlar

- Root yetkisi almış bir saldırgan denetimi de yanıltabilir. Temiz sonuç, sunucunun temiz olduğunu kanıtlamaz.
- Yalnız TCP portlarına bakar. Sağlayıcının panelindeki güvenlik duvarını göremez.
- Dosya karşılaştırması Debian, Ubuntu, Fedora ve RHEL ailesinde çalışır.
- Bilgisayar denetimi macOS'ta şifresiz Wi-Fi ağlarını, Windows'ta ekran kilidini okuyamaz; nereden bakılacağını yazar.
- Klavye ile bilgisayar arasına takılan cihazı program göremez.
- `link`: listede olmamak güvenli demek değildir. Kısaltılmış adres sorgulanamaz. Liste Türkiye ağırlıklıdır.

Ekibinizin kuralları için: [Ekip yönergesi](ekip-yonergesi.md)
