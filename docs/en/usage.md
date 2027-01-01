# Usage

[Türkçe](../tr/kullanim.md) | **English**

![Commands](../img/commands-en.png)

Every command starts with `./.oneshot/oneshot`, on Windows with `.oneshot\oneshot.cmd`.

| Command | What it does |
|---|---|
| `scan .` | Looks for code flaws, vulnerable packages and secrets |
| `web https://example.com` | Checks HTTPS, headers, cookies, email and DNS settings |
| `password` | Checks a password against known leaks |
| `shield http://localhost:3000` | Puts the [shield](shield.md) in front of your app |
| `shield test` | Is the shield running and blocking |
| `fail2ban on` | [Bans attacking addresses](fail2ban.md) |
| `backup /mnt/disk/backup .` | Makes and verifies an encrypted backup |
| `restore /mnt/disk/backup restored` | Unpacks the latest backup into an empty folder |
| `setup` | Changes settings with questions |
| `logs report` | [Who was blocked](logs.md) |
| `update` | [Moves to the new version](updates.md) |
| `verify` | Checks whether the installed tools were altered |
| `tool gitleaks dir .` | Runs one tool directly |
| `help scan` | Short help with examples |

> [!WARNING]
> Use `web` only on your own site. If you lose the backup password, the backup cannot be opened.

## Language

The language chosen at setup is used. For one command: `ONESHOT_LANG=en ./.oneshot/oneshot scan .`

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Clean or done |
| 1 | Findings |
| 2 | A tool failed, the result is incomplete |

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
