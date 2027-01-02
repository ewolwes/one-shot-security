# Usage

[Türkçe](../tr/kullanim.md) | **English**

![Commands](../img/commands-en.png)

Every command starts with `./.oneshot/oneshot`, on Windows with `.oneshot\oneshot.cmd`.

| Command | What it does |
|---|---|
| **Scanning** | |
| `scan [folder]` | Looks for code flaws, vulnerable packages and secrets |
| `web https://example.com [domain]` | Checks HTTPS, headers, cookies, email and DNS |
| `server` | [VPS check](server-check.md): SSH, firewall, ports, updates, altered files |
| `server on` | Schedules the check. Also `status` and `off` |
| `device` | Checks the computer you use to reach the server |
| `link "https://..."` | Looks up a suspicious link in the list of malicious addresses without opening it |
| `password` | Checks whether a password is in known leaks |
| **[Shield](shield.md)** | |
| `shield http://localhost:3000` | Puts the shield in front of your app |
| `shield test` | Is it running and blocking |
| `shield status` | State of the containers |
| `shield logs [lines]` | Container output |
| `shield restart` | Restarts with the new settings |
| `shield stop` | Stops it |
| **[fail2ban](fail2ban.md)** | |
| `fail2ban on [address]` | Turns banning on and allows the given address |
| `fail2ban test` | Does a ban really take effect |
| `fail2ban status` | Who is banned |
| `fail2ban unban ADDRESS` | Lifts a ban |
| `fail2ban off` | Removes the settings of this toolkit |
| **[Gateway](server-check.md#gateway-alert)** | |
| `gateway on` | Reports a change of the gateway's hardware address. Also `status` and `off` |
| **Backup** | |
| `backup [TARGET] [folder]` | Makes and verifies an encrypted backup |
| `restore TARGET FOLDER` | Unpacks the latest backup into an empty folder |
| **[Logs](logs.md)** | |
| `logs` | Recent activity |
| `logs report` | Blocked and banned addresses |
| `logs scan` | Output of the last scan. Also `web`, `server`, `device`, `backup`, `restore`, `update`, `verify`, `autoupdate` |
| `logs shield` | Latest shield logs. Also `fail2ban` |
| `logs export incident.tar.gz` | Packs the logs with a SHA-256 checksum |
| **Maintenance** | |
| `setup` | Opens the [menu](menu.md) |
| `update` | [Moves to the new version](updates.md). `--check` only looks, `--yes` does not ask |
| `autoupdate on` | Updates every night. Also `status` and `off` |
| `verify` | Checks that installed tools were not altered |
| `tool gitleaks dir .` | Runs one tool directly: `opengrep`, `gitleaks`, `osv-scanner`, `restic` |
| `skills [folder]` | Copies the [ready-made skills](skills.md) |
| `version` | Shows the version |
| `help [command]` | Short help with examples |

> [!WARNING]
> Use `web` only on your own site. If you lose the backup password, the backup cannot be opened.

## Language

The language chosen at setup is used. For one command: `ONESHOT_LANG=en ./.oneshot/oneshot scan .`

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Clean or done |
| 1 | There are findings or something is missing. For `update --check`: a new version is available |
| 2 | The command or a tool did not run, the result is incomplete |

## False alarms

Check the finding. If it really is wrong, add a comment to that line: `gitleaks:allow` for secrets, `nosemgrep` for code flaws.

## Automatic scans on GitHub

Save [project-ci.yml](../project-ci.yml) in your project as `.github/workflows/security.yml`.

## What leaves your computer

- `scan`: package names and versions are sent to osv.dev and deps.dev. Your code is not sent.
- `password`: only the first 5 characters of the password hash go to Have I Been Pwned.
- `web`: your domain name is looked up through Cloudflare DNS.

## Limits

Code rules cover Python, JavaScript, TypeScript, PHP, C# and Java. They catch common patterns and do not replace a full review. Files with broken syntax are skipped.
