# Usage

[Türkçe](../tr/kullanim.md) | **English**

![Commands and what they do](../img/commands-en.png)

On Windows, type `.oneshot\oneshot.cmd` instead of `./.oneshot/oneshot`.

| Command | What it does |
|---|---|
| `./.oneshot/oneshot scan .` | Looks for code flaws, vulnerable packages and secrets |
| `./.oneshot/oneshot web https://example.com` | Checks HTTPS, headers, cookies, email and DNS settings |
| `./.oneshot/oneshot shield http://localhost:3000` | Puts the [shield](shield.md) in front of your app |
| `./.oneshot/oneshot shield stop` | Stops the shield |
| `./.oneshot/oneshot backup /mnt/disk/backup .` | Makes and verifies an encrypted backup |
| `./.oneshot/oneshot restore /mnt/disk/backup restored` | Unpacks the latest backup into an empty folder |
| `./.oneshot/oneshot password` | Checks a password against known leaks |
| `./.oneshot/oneshot verify` | Checks whether the installed tools were altered |

> [!WARNING]
> Use `web` only on your own site. If you lose the backup password, the backup cannot be opened.

## Reading the output

| Output | Meaning |
|---|---|
| `[TEMIZ]` | Clean |
| `[BULGU]` | Something was found |
| `[ATLANDI]` | Skipped, nothing to scan |
| `[HATA]` | A tool failed, the result is incomplete |
| `[OK]` / `[EKSIK]` | Setting is in place / missing |

Lines in the `OZET` (summary) block, in order: secrets in files, secrets in git history, vulnerable or malicious packages, code flaws.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Clean |
| 1 | Findings |
| 2 | A tool failed, the result is incomplete |

## Automatic scans on GitHub

Save [project-ci.yml](../project-ci.yml) in your project as `.github/workflows/security.yml`.

## What leaves your computer

- `scan`: package names and versions are sent to osv.dev and deps.dev. Your code is not sent.
- `password`: only the first 5 characters of the password hash go to Have I Been Pwned.
- `web`: your domain name is looked up through Cloudflare DNS.

## Limits

Code rules cover Python, JavaScript, TypeScript, PHP, C# and Java. They catch common patterns and do not replace a full review. Files with broken syntax are skipped.
