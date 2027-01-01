# Plan ve araç seçimi

**Türkçe** | [English](../en/plan.md)

## 1. Araçlar

| Araç | Sürüm | İşi | Resmî depo | Lisans |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Kodda enjeksiyon, XSS ve oturum hatası arar | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Dosyalarda ve git geçmişinde parola ve anahtar arar | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Açıklı ve zararlı paketleri bulur | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Şifreli yedek alır ve doğrular | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS | Canlıda saldırı isteklerini süzer, hız sınırlar | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |

## 2. Seçme kuralları

- Yalnız yayıncının kendi GitHub sürümü veya resmî Docker imajı kullanılır.
- Sürüm ve SHA-256 özeti `tools.lock` içinde sabittir. Docker imajı da özetiyle sabittir.
- Yeni sürüm en az 7 gün bekletilir, çünkü ele geçirilmiş sürümler çoğu zaman ilk günlerde fark edilir.

Alınmayanlar:

- **Trivy**: Mart 2026'da ele geçirildi ve zararlı sürüm yayımlandı ([duyuru](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)). Sonradan temizlendi, ama paket taramasını OSV-Scanner zaten yapıyor.
- **Nuclei**: izinsiz sitelere karşı kullanılabildiği için alınmadı.

## 3. Doğrulama

| Kontrol | Durum |
|---|---|
| Gitleaks, OSV-Scanner, restic özetleri yayıncının özet dosyasıyla aynı | Yapıldı |
| Opengrep özeti GitHub sürüm kaydıyla aynı | Yapıldı |
| Opengrep sürüm imzası ve restic GPG imzası (`tests/upstream.sh`) | Yazıldı, çalıştırılacak |
| ClamAV virüs taraması | Yapılacak |
| Linux x64 uçtan uca test (`tests/run.sh`) | 31/31 geçti |
| Linux ARM, macOS, Windows | Çalıştırılacak |
| Kalkan (`tests/shield.sh`), Docker'sız | 21/21 geçti |
| Kalkan, Docker ile | Çalıştırılacak |

Bütün satırlar tamamlanınca v1.0.0 yayımlanır.

## 4. Sürüm güncelleme

1. Yeni sürümün 7 günü dolmuş ve güvenlik duyuruları kontrol edilmiş olmalı.
2. `tools.lock` içinde sürüm, adres ve özet değiştirilir. Özet dosyasının adı değiştiyse `tests/upstream.sh` de güncellenir.
3. Bütün testler geçmeden yeni sürüm yayımlanmaz.
