# Değişiklikler / Changelog

## 1.4.0

- Sunucu, bilgisayar, bağlantı ve geçit denetimleri kurulum menüsünde; her birinin kendi ayarı var. / Server, computer, link and gateway checks are in the setup menu, each with its own settings.
- `server on`: sunucu denetimi her gün veya her hafta kendiliğinden çalışır. / The server check can run by itself every day or week.
- İzin verilen portlar, atlanan bölümler, kendi engel listeniz, geçit denetim süresi. / Allowed ports, skipped sections, your own block list, gateway interval.
- Bütün araçlar çıkarılınca kurulumun sessizce durması düzeltildi. / Fixed the installation stopping silently when all tools were removed.
- Not: 1.4.0, Apple işlemcili (M serisi) Mac'lerde denenmedi, GitHub boş test makinesi veremedi. Intel Mac, Linux ve Windows testleri geçti. / Note: 1.4.0 was not tested on Apple silicon (M series) Macs because GitHub had no free test machine. Intel Mac, Linux and Windows tests passed.

## 1.3.0

- `server`: VPS denetimi; SSH, güvenlik duvarı, açık portlar, güncellemeler, değiştirilmiş sistem dosyaları, hesaplar. / VPS check: SSH, firewall, open ports, updates, altered system files, accounts.
- `device`: yönetici bilgisayarının denetimi. / Check of the admin's computer.
- `link`: şüpheli bağlantıyı resmî zararlı adres listesinde arar. / Looks up a suspicious link in an official list of malicious addresses.
- `gateway`: ağ geçidinin donanım adresi değişince haber verir. / Reports a change of the gateway's hardware address.
- Yazdırılabilir ekip yönergesi. / Printable team policy.
- Not: 1.3.0, Apple işlemcili (M serisi) Mac'lerde denenmedi, GitHub boş test makinesi veremedi. Intel Mac, Linux ve Windows testleri geçti. / Note: 1.3.0 was not tested on Apple silicon (M series) Macs because GitHub had no free test machine. Intel Mac, Linux and Windows tests passed.

## 1.2.1

- Belgeler: menü, bütün ayarlar, bütün komutlar ve hazır ayar şablonu (`settings.example.conf`). / Docs: menu, all settings, all commands and a ready settings template (`settings.example.conf`).
- Yardımda yanlış alarm işaretleri düzeltildi: `gitleaks:allow` ve `nosemgrep` küçük harfle yazılır. / Fixed the false alarm markers in the help: `gitleaks:allow` and `nosemgrep` are lower case.
- Belgelerin programla aynı kaldığını denetleyen testler. / Tests that keep the docs in step with the program.
- Not: 1.2.1, Apple işlemcili (M serisi) Mac'lerde denenmedi, GitHub boş test makinesi veremedi. 1.2.0 orada denendi ve geçti. Intel Mac, Linux ve Windows testleri geçti. / Note: 1.2.1 was not tested on Apple silicon (M series) Macs because GitHub had no free test machine. 1.2.0 was tested there and passed. Intel Mac, Linux and Windows tests passed.

## 1.2.0

- Bot kontrolü: giriş sayfasında veya bütün sitede, yerleşik ya da Cloudflare Turnstile ile. / Bot check on the login page or the whole site, built-in or with Cloudflare Turnstile.
- Giriş alanları: kullanıcı adı ve parola için uzunluk ve karakter denetimi. / Login fields: length and character checks for user name and password.
- Kurulumda tek ana sayfa: bütün parçalar ve ayarları bir arada. / One main page in setup with all parts and their settings.
- Tarama artık geçici klasörünü siliyor ve sonunda hata satırı yazmıyor. / The scan now removes its temporary folder and no longer prints an error line at the end.
- Kurulum komutu, yalnız testleri geçen sürümü gösteren `stable` dalını kullanıyor. / The install command uses the `stable` branch, which only points to tested releases.
- Haftalık güncelleme aracı düzeltildi. / Fixed the weekly update tool.
- Not: Apple işlemcili (M serisi) Mac testi yayın anında yapılamamıştı; aynı gün sonradan yapıldı ve geçti. / Note: The Apple silicon (M series) Mac test could not run at release time; it ran later the same day and passed.

## 1.1.0

- Sorularla kurulum: dil, parça seçimi, açıklamalı ayarlar, ilerleme animasyonu. / Guided setup: language, parts, explained settings, progress animation.
- `fail2ban`: SSH ve web saldırganını yasaklar. / Bans SSH and web attackers.
- `logs`: bütün kayıtlar tek klasörde, rapor ve olay paketi. / All logs in one folder, report and incident package.
- `update` ve `autoupdate`: yeni sürüme geçer, sorun çıkarsa geri döner. / Move to a new version, roll back on failure.
- Kalkan: iki kural kanalı, Docker ağı desteği, kendi kurallarınız. / Shield: two rule channels, Docker network support, your own rules.
- Türkçe ve İngilizce çıktı, 9 hazır skill, güvenli sistem rehberi ve örneği. / Output in Turkish and English, 9 skills, secure system guide and example.
- Taramalar aynı anda çalışır, değişmeyen araç yeniden indirilmez. / Scans run in parallel, unchanged tools are not downloaded again.

## 1.0.0

- İlk sürüm. / First release.
