# Plan and tool selection

[Türkçe](../tr/plan.md) | **English**

## 1. Tools

| Tool | Version | Job | Official repo | License |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Finds injection, XSS and session flaws in code | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Finds passwords and keys in files and git history | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Finds vulnerable and malicious packages | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Makes and verifies encrypted backups | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS | Filters attack requests in production, limits rates | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |

## 2. Selection rules

- Only the publisher's own GitHub release or official Docker image is used.
- Version and SHA-256 are pinned in `tools.lock`. The Docker image is pinned by digest.
- New releases wait at least 7 days, because compromised releases are often noticed in the first days.

Left out:

- **Trivy**: it was compromised in March 2026 and a malicious version was published ([advisory](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)). It was cleaned up later, but OSV-Scanner already covers package scanning.
- **Nuclei**: left out because it can be used against sites without permission.

## 3. Verification

| Check | Status |
|---|---|
| Gitleaks, OSV-Scanner and restic hashes match the publisher's checksum file | Done |
| Opengrep hash matches the GitHub release record | Done |
| Opengrep release signature and restic GPG signature (`tests/upstream.sh`) | Written, to be run |
| ClamAV virus scan | To do |
| Linux x64 end-to-end test (`tests/run.sh`) | 31/31 passed |
| Linux ARM, macOS, Windows | To be run |
| Shield (`tests/shield.sh`), without Docker | 21/21 passed |
| Shield, with Docker | To be run |

v1.0.0 is published when every row is done.

## 4. Updating versions

1. The new release must be at least 7 days old and its security advisories checked.
2. Change the version, URL and hash in `tools.lock`. If the checksum file name changed, update `tests/upstream.sh` too.
3. No new version is published until all tests pass.
