# Plan and tool selection

[Türkçe](../tr/plan.md) | **English**

## 1. Tools

| Tool | Version | Job | Official repo | License |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Finds injection, XSS and session flaws in code | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Finds passwords and keys in files and git history | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Finds vulnerable and malicious packages | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Makes and verifies encrypted backups | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS, 4.32.0 | Filters attack requests in production, limits rates | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |
| fail2ban | Debian / Ubuntu package | Bans attacking addresses (SSH and web) | [fail2ban/fail2ban](https://github.com/fail2ban/fail2ban) | GPL-2.0 |

## 2. Selection rules

- Only the publisher's own GitHub release or official Docker image is used.
- Version and SHA-256 are pinned in `tools.lock` and `shield/images.lock`. fail2ban is the signed package of the distribution.
- New releases wait at least 7 days, because compromised releases are often noticed in the first days.

Left out:

- **Trivy**: it was compromised in March 2026 and a malicious version was published ([advisory](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)). It was cleaned up later, but OSV-Scanner already covers package scanning.
- **CrowdSec**: a good tool, but here it would do the same job as fail2ban. It needs separate services and by default sends attack data to its own central service. If you already use it, keep it and leave the `fail2ban` part out.
- **Nuclei**: left out because it can be used against sites without permission.

## 3. Verification

| Check | Status |
|---|---|
| Gitleaks, OSV-Scanner and restic hashes match the publisher's checksum file | Done |
| Opengrep hash matches the GitHub release record | Done |
| Opengrep release signature and restic GPG signature (`tests/upstream.sh`) | Passed |
| ClamAV virus scan | Clean |
| Install, scan, logs, backup, update: Linux, macOS, Windows (`tests/run.sh`) | Passed |
| Shield with Docker (`tests/shield.sh`) | Passed |
| fail2ban: Debian 12, Debian 13, Ubuntu 24.04 (`tests/fail2ban.sh`) | Passed |
| Server check and gateway: the same three systems (`tests/server.sh`) | Passed |

These tests run on GitHub Actions after every code change and every Monday. A release is published automatically when all of them pass. The exception is when GitHub has no free Apple silicon Mac: 1.2.0 was tested there after the release and passed, 1.2.1, 1.3.0 and 1.4.0 were released without that test. Version updates: [Updates](updates.md)
