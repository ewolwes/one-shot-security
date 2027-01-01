![One Shot Security](docs/img/banner-en.png)

[Türkçe](README.md) | **English**

A free, open source security toolkit that installs into your project with one command. It scans your code, audits your site, puts a shield in front of your app and makes backups.

## Quick start

On Linux and macOS, in your project folder:

```bash
git clone --depth 1 https://github.com/ewolwe-hermes/one-shot-security.git .oneshot
./.oneshot/install.sh
./.oneshot/oneshot scan .
```

On Windows, install [Git for Windows](https://git-scm.com/download/win) first. Run the same `git clone` command, then double-click `install.cmd` in the `.oneshot` folder.

No admin rights needed. Everything stays in the `.oneshot` folder. Details: [Installation](docs/en/install.md)

> [!NOTE]
> Command output is currently in Turkish. The [usage guide](docs/en/usage.md) explains every result in English.

## What it does

![Commands and what they do](docs/img/commands-en.png)

If a tool fails to run, the result is never reported as clean. It is shown as `[HATA]` (error).

## What covers which attack

![24 attacks and the command that covers each](docs/img/map-en.png)

> [!IMPORTANT]
> No toolkit makes a project impossible to attack. This one reduces risk. Remaining risk for each attack: [Attack table](docs/en/attacks.md)

## Tools

| Tool | Version | Job | Official repo | License |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Finds injection, XSS and session flaws in code | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Finds passwords and keys in files and git history | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Finds vulnerable and malicious packages | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Makes and verifies encrypted backups | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS | Filters attack requests in production, limits rates | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |

The installer downloads the first four. The fifth is a Docker image, downloaded only when you run `oneshot shield`. How they were chosen: [Plan and tool selection](docs/en/plan.md)

## Why the install is safe

![How installation works](docs/img/install-en.png)

## Documentation

| Document | Contents |
|---|---|
| [Installation](docs/en/install.md) | Requirements, options, removal |
| [Usage](docs/en/usage.md) | Commands, exit codes, automatic scans on GitHub |
| [Shield](docs/en/shield.md) | WAF settings and going live |
| [Attack table](docs/en/attacks.md) | 24 attacks, what is done, remaining risk |
| [Checklist](docs/en/checklist.md) | Attacks no program can stop |
| [Plan and tool selection](docs/en/plan.md) | Tools, verification, version updates |

## Test status

| Part | Status |
|---|---|
| Linux x64: install, scan, git hook, backup | 31 of 31 tests passed (1 January 2027) |
| Linux ARM, macOS, Windows | Test written, not run yet |
| Shield: blocking, rate limits, cookies | 21 of 21 tests passed (same image and settings, Linux x64, without Docker) |
| Shield: starting with Docker | Not run yet. Do not use in production |

You can run the tests yourself: `tests/run.sh` and `tests/shield.sh`.

## Contributing and license

Report vulnerabilities: [SECURITY.md](SECURITY.md). License: [MIT](LICENSE). Tools are downloaded under their own licenses.
