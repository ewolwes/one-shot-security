![One Shot Security](docs/img/banner-en.png)

[Türkçe](README.md) | **English**

[Quick start](#quick-start) · [Menu](docs/en/menu.md) · [Commands](docs/en/usage.md) · [Settings](docs/en/settings.md) · [Attack table](docs/en/attacks.md) · [Documentation](#documentation)

A free, open source security toolkit that installs into your project with one command. It scans your code, audits your site, filters live attacks, bans attackers, makes backups and updates itself.

## Quick start

In your project folder:

```bash
git clone --depth 1 --branch stable https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

On Windows, install [Git for Windows](https://git-scm.com/download/win) first. Instead of the second line, double-click `install.cmd` in the `.oneshot` folder.

Setup asks for your language, lets you choose the parts and asks only the settings that matter. Enter keeps the standard value.

![Setup](docs/img/install-demo-en.svg)

## What it protects, and when

![Overview](docs/img/overview-en.png)

> [!IMPORTANT]
> No toolkit makes a project impossible to attack. This one reduces risk. Remaining risk for each attack: [Attack table](docs/en/attacks.md)

## Commands

![Commands](docs/img/commands-en.png)

```bash
./.oneshot/oneshot scan .                         # scan code, packages and secrets
./.oneshot/oneshot web https://example.com        # audit site settings
./.oneshot/oneshot shield http://localhost:3000   # shield against SQL Injection and XSS
./.oneshot/oneshot server                         # check the server (VPS)
./.oneshot/oneshot fail2ban on                    # ban attacking addresses
./.oneshot/oneshot logs report                    # who was blocked
./.oneshot/oneshot help                           # short help with examples
```

On Windows, type `.oneshot\oneshot.cmd` instead of `./.oneshot/oneshot`.

## Main page of the setup

![Main page](docs/img/setup-en.png)

Type a number to add, set up or remove a part. Every line explained: [Menu](docs/en/menu.md). Ready settings template: [settings.example.conf](settings.example.conf)

## Login page protection

![Login protection](docs/img/login-en.png)

## What covers which attack

![25 attacks](docs/img/map-en.png)

## Tools and versions

| Tool | Version | Job | Official repo | License |
|---|---|---|---|---|
| Opengrep | 2.2.0 | Finds injection, XSS and session flaws in code | [opengrep/opengrep](https://github.com/opengrep/opengrep) | LGPL-2.1 |
| Gitleaks | 8.30.1 | Finds passwords and keys in files and git history | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | MIT |
| OSV-Scanner | 2.8.1 | Finds vulnerable and malicious packages | [google/osv-scanner](https://github.com/google/osv-scanner) | Apache-2.0 |
| restic | 0.20.0 | Makes and verifies encrypted backups | [restic/restic](https://github.com/restic/restic) | BSD-2-Clause |
| OWASP CRS, ModSecurity (nginx) | 4.25.3 LTS, 4.32.0 | Filters attack requests in production, limits rates | [coreruleset/modsecurity-crs-docker](https://github.com/coreruleset/modsecurity-crs-docker) | Apache-2.0 |
| fail2ban | Debian / Ubuntu package | Bans attacking addresses (SSH and web) | [fail2ban/fail2ban](https://github.com/fail2ban/fail2ban) | GPL-2.0 |

Everything is downloaded from the publisher's own source. A tool whose SHA-256 does not match is not installed. fail2ban is the tested system package of your distribution.

## Example of a secure system

![Secure system](docs/img/secure-en.png)

Separate Docker networks, closed ports and server settings, step by step: [Secure system guide](docs/en/secure-system.md). Working example: [examples/secure-stack](examples/secure-stack/compose.yaml)

## Documentation

| Document | Contents |
|---|---|
| [Installation](docs/en/install.md) | Questions, unattended install, removal |
| [Menu](docs/en/menu.md) | Main page of the setup, keys, what each line asks |
| [Settings](docs/en/settings.md) | All settings, standard values, ready template |
| [Usage](docs/en/usage.md) | All commands and exit codes |
| [Secure system guide](docs/en/secure-system.md) | Docker networks, server, OWASP Top 10: step by step |
| [Shield](docs/en/shield.md) | WAF settings, false alarms, your own rules |
| [Login protection](docs/en/login-protection.md) | Bot check, Cloudflare Turnstile, user name and password checks |
| [Server check](docs/en/server-check.md) | VPS, admin computer, gateway, suspicious links |
| [Team policy](docs/en/team-policy.md) | One page to print and sign |
| [fail2ban](docs/en/fail2ban.md) | Ban settings, what to do if locked out |
| [Logs](docs/en/logs.md) | Logging procedure for each tool, incident steps |
| [Updates](docs/en/updates.md) | Tools, WAF rules, when a new attack appears |
| [Ready-made skills](docs/en/skills.md) | Let your AI assistant do the work |
| [Attack table](docs/en/attacks.md) | 25 attacks, what is done, remaining risk |
| [Checklist](docs/en/checklist.md) | Attacks no program can stop on its own |
| [Tool selection](docs/en/plan.md) | Versions, verification, tests |

## Test status

These run on GitHub Actions after every code change and every Monday:

| Test | Environment |
|---|---|
| Install, scan, logs, backup, update, questions | Linux x64, Linux ARM, macOS Intel, macOS Apple, Windows |
| Shield: real attack requests, speed, rollback, example Docker networks | Docker, Linux |
| fail2ban: real SSH attack, lockout, forged logs; server check: a server left weak on purpose | Debian 12, Debian 13, Ubuntu 24.04 |
| Publisher hashes, signatures, ClamAV virus scan | Linux |

## Contributing and license

Report vulnerabilities: [SECURITY.md](SECURITY.md). Changes: [CHANGELOG.md](CHANGELOG.md). License: [MIT](LICENSE). Tools are downloaded under their own licenses.
