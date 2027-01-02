# Değişiklikler / Changelog

## 1.2.0

- Bot kontrolü: giriş sayfasında veya bütün sitede, yerleşik ya da Cloudflare Turnstile ile. / Bot check on the login page or the whole site, built-in or with Cloudflare Turnstile.
- Giriş alanları: kullanıcı adı ve parola için uzunluk ve karakter denetimi. / Login fields: length and character checks for user name and password.
- Kurulumda tek ana sayfa: bütün parçalar ve ayarları bir arada. / One main page in setup with all parts and their settings.
- Tarama artık geçici klasörünü siliyor ve sonunda hata satırı yazmıyor. / The scan now removes its temporary folder and no longer prints an error line at the end.
- Kurulum komutu, yalnız testleri geçen sürümü gösteren `stable` dalını kullanıyor. / The install command uses the `stable` branch, which only points to tested releases.
- Haftalık güncelleme aracı düzeltildi. / Fixed the weekly update tool.
- Not: Bu sürüm Apple işlemcili (M serisi) Mac'lerde denenmedi, GitHub boş test makinesi veremedi. Intel Mac, Linux ve Windows testleri geçti. / Note: This release was not tested on Apple silicon (M series) Macs because GitHub had no free test machine. Intel Mac, Linux and Windows tests passed.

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
