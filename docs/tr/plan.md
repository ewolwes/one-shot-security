# Plan ve araç seçimi

**Türkçe** | [English](../en/plan.md)

## 1. Araçlar

| Araç | Sürüm | İşi | Resmî depo | Lisans |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Kodda enjeksiyon, XSS ve oturum hatası arar | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Dosyalarda ve git geçmişinde parola ve anahtar arar | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Açıklı ve zararlı paketleri bulur | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Şifreli yedek alır ve doğrular | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS, 4.32.0 | Canlıda saldırı isteklerini süzer, hız sınırlar | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |
| fail2ban | Debian / Ubuntu paketi | Saldıran adresi yasaklar (SSH ve web) | [fail2ban/fail2ban](https://github.com/fail2ban/fail2ban) | GPL-2.0 |

## 2. Seçme kuralları

- Yalnız yayıncının kendi GitHub sürümü veya resmî Docker imajı kullanılır.
- Sürüm ve SHA-256 özeti `tools.lock` ve `shield/images.lock` içinde sabittir. fail2ban dağıtımın imzalı paketidir.
- Yeni sürüm en az 7 gün bekletilir, çünkü ele geçirilmiş sürümler çoğu zaman ilk günlerde fark edilir.

Alınmayanlar:

- **Trivy**: Mart 2026'da ele geçirildi ve zararlı sürüm yayımlandı ([duyuru](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)). Sonradan temizlendi, ama paket taramasını OSV-Scanner zaten yapıyor.
- **CrowdSec**: iyi bir araçtır, ama burada fail2ban ile aynı işi yapardı. Ayrı servisler ister ve varsayılan ayarda saldırı bilgisini kendi merkezine gönderir. Zaten kullanıyorsanız onda kalın, `fail2ban` parçasını seçmeyin.
- **Nuclei**: izinsiz sitelere karşı kullanılabildiği için alınmadı.

## 3. Doğrulama

| Kontrol | Durum |
|---|---|
| Gitleaks, OSV-Scanner, restic özetleri yayıncının özet dosyasıyla aynı | Yapıldı |
| Opengrep özeti GitHub sürüm kaydıyla aynı | Yapıldı |
| Opengrep sürüm imzası ve restic GPG imzası (`tests/upstream.sh`) | Geçti |
| ClamAV virüs taraması | Temiz |
| Kurulum, tarama, kayıt, yedek, güncelleme: Linux, macOS, Windows (`tests/run.sh`) | Geçti |
| Kalkan, Docker ile (`tests/shield.sh`) | Geçti |
| fail2ban: Debian 12, Debian 13, Ubuntu 24.04 (`tests/fail2ban.sh`) | Geçti |
| Sunucu denetimi ve ağ geçidi: aynı üç sistem (`tests/server.sh`) | Geçti |

Bu testler GitHub Actions'ta her kod değişikliğinde ve her pazartesi çalışır. Sürüm, testlerin hepsi geçince kendiliğinden yayımlanır. İstisna, GitHub Apple işlemcili Mac veremediği zamanlardır: 1.2.0 orada yayından sonra denendi ve geçti, 1.2.1, 1.3.0 ve 1.4.0 orada denenmeden yayımlandı. Sürüm yenileme: [Güncelleme](guncelleme.md)
