# Installation

[Türkçe](../tr/kurulum.md) | **English**

```bash
git clone --depth 1 --branch stable https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

![Setup questions](../img/setup-en.png)

## Questions

| Part | What is asked | Standard |
|---|---|---|
| opengrep | Which code flaws to show | all |
| restic | Where backups go | empty |
| Shield (WAF) | Address of your app, block or watch, port, login attempts per minute, rule channel, strictness, proxy | block, 8080, 10, lts, 1 |
| Bot Check | Built-in or Cloudflare Turnstile, which pages, how many minutes | built-in, login, 60 |
| Login Fields | User name and password length, allowed characters | 3-64, 8-128 |
| fail2ban | How many failed attempts, within what time, how long a ban, addresses that are never banned | 5, 10m, 10m |
| Logs | How many days to keep, send to the system log or not | 90, no |

On the main page, type a number to add a part and answer its questions. Type the number of a selected part to change its settings or remove it. Enter starts the installation. Only parts your machine can run are listed: the shield needs Docker, fail2ban needs Debian or Ubuntu.

To change things later: `./.oneshot/oneshot setup`. Every line of the menu: [Menu](menu.md)

## Requirements

| System | Needs |
|---|---|
| Linux (x64, ARM64) | `bash`, `git`, `curl`, `tar`, `bzip2` |
| macOS (Intel, Apple) | `git` |
| Windows 10 and 11 | [Git for Windows](https://git-scm.com/download/win) |

You need about 300 MB of free space.

## Without questions

```bash
./.oneshot/install.sh --yes
./.oneshot/install.sh --yes --without restic
SHIELD_BACKEND=http://localhost:3000 F2B_MAXRETRY=3 \
  ./.oneshot/install.sh --yes --with bot-check,login-guard,fail2ban,autoupdate
```

To install with the same settings on many servers, fill in the [settings template](settings.md#installing-with-the-template). All setting names: [Settings](settings.md)

## What changes in your project

- A `.oneshot` folder is added, and git ignores it.
- A git hook is installed that stops commits containing secrets. An existing hook is left alone.
- Only if you choose fail2ban, a system package is installed and the admin password is needed.

![How installation works](../img/install-en.png)

## Removal

`./.oneshot/install.sh --uninstall` removes the tools, the hook, the shield, the fail2ban settings and the scheduled task. Then you can delete the `.oneshot` folder.

## Troubleshooting

| Message | Fix |
|---|---|
| `SHA-256 mismatch` | The file is damaged or altered. Try again, and [report it](../../SECURITY.md) if it continues |
| `download failed` | Check your internet or proxy settings |
| The animation looks broken | `ONESHOT_ANIMATION=0 ./.oneshot/install.sh` |
