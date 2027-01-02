# Settings

[Türkçe](../tr/ayarlar.md) | **English**

All settings are in one file: `.oneshot/settings.conf`. Updates keep it, git ignores it, and only the user who installed the toolkit can read it.

| How to change them | When |
|---|---|
| `./.oneshot/oneshot setup` | Easiest: with questions, from the [menu](menu.md) |
| In front of a command: `F2B_MAXRETRY=3 ./.oneshot/oneshot fail2ban on` | One setting. It is remembered |
| By filling in the template | The same settings on many servers |

## Installing with the template

[settings.example.conf](../../settings.example.conf) has every setting with its standard value.

```bash
cp .oneshot/settings.example.conf .oneshot/settings.conf
chmod 600 .oneshot/settings.conf
nano .oneshot/settings.conf
./.oneshot/install.sh --yes
```

- Each line is `NAME=value`, with no spaces or quotes around the value.
- An empty setting gets its standard value. An invalid value in the file is ignored too.
- After a change, refresh the running part: `oneshot shield restart` for the shield, `oneshot fail2ban on` for bans, `oneshot server on` for the scheduled check, `oneshot gateway on` for the gateway.

## General

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `ONESHOT_LANG` | - | `tr`, `en` | Screen language. Empty: language of the system |
| `ONESHOT_COMPONENTS` | `opengrep,gitleaks,osv-scanner,restic` | part names, comma separated | Installed parts. In a git project setup also adds `hook` |
| `ONESHOT_LOG_DAYS` | `90` | 1-9999 | Days to keep command logs |
| `ONESHOT_SYSLOG` | `no` | `yes`, `no` | Also write events to the system log |
| `SCAN_LEVEL` | `all` | `all`, `error` | `error`: only clear code flaws |
| `BACKUP_TARGET` | - | folder or restic address | Where backups are written |

## Shield

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `SHIELD_BACKEND` | - | `http://localhost:3000` | Address of your app. Needed for the shield |
| `SHIELD_NETWORK` | - | Docker network name | Network of your app if it runs in Docker |
| `SHIELD_CHANNEL` | `lts` | `lts`, `current` | `current`: also gets new attack rules |
| `SHIELD_MODE` | `On` | `On`, `DetectionOnly` | `DetectionOnly`: only logs, does not block |
| `SHIELD_BIND` | `127.0.0.1` | IP | Address the shield listens on |
| `SHIELD_PORT` | `8080` | 1-65535 | Port visitors use |
| `SHIELD_PARANOIA` | `1` | 1-4 | Rule strictness. Higher means more false alarms |
| `SHIELD_LOGIN_RATE` | `10` | 1-9999 | Login attempts per minute for one address |
| `SHIELD_LOGIN_PATHS` | `login,signin,sign-in,logon,signup,register,giris` | comma separated | Words in the address of login and sign-up pages |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | IP, comma separated | Address of the HTTPS proxy in front |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | header name | Header in which the proxy sends the visitor address |

## Bot Check

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `CHECK_SCOPE` | `login` | `login`, `all` | `all`: every page |
| `CHECK_MINUTES` | `60` | 1-9999 | Minutes before a visitor is checked again |
| `CHECK_SKIP` | - | `/api/,/webhook` | Addresses that are never checked |
| `TURNSTILE_SITEKEY` | - | Cloudflare | Site Key. Empty: the built-in check is used |
| `TURNSTILE_SECRET` | - | Cloudflare | Secret Key. Keep it out of git and chats |

## Login Fields

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `LOGIN_USER_LENGTH` | `3-64` | shortest-longest | User name length |
| `LOGIN_USER_CHARS` | `ascii` | `ascii`, `any` | `ascii`: letters, digits and `. _ @ + -` |
| `LOGIN_PASS_LENGTH` | `8-128` | shortest-longest | Password length |

## fail2ban

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `F2B_MAXRETRY` | `5` | 1-99 | Failed SSH attempts before a ban |
| `F2B_FINDTIME` | `10m` | `10m`, `1h`, `1d` | Time window for attempts |
| `F2B_BANTIME` | `10m` | `10m`, `1h`, `1d` | First ban. Grows for repeat offenders, up to 1 week |
| `F2B_ALLOW` | - | IP, comma separated | Addresses that are never banned |
| `F2B_WEB` | `no` | `yes`, `no` | Also ban attackers of the shield |

## Checks

| Setting | Standard | Values | Meaning |
|---|---|---|---|
| `SERVER_SCHEDULE` | `off` | `off`, `daily`, `weekly` | Should the server check run by itself. Weekly: Mondays |
| `SERVER_TIME` | `07:00` | `HH:MM` | Time of the check, in the server's time zone |
| `SERVER_PORTS` | - | `25,587` | Ports opened on purpose, not reported |
| `SERVER_SKIP` | - | `ssh`, `network`, `updates`, `system` | Sections that are not checked, comma separated |
| `GATEWAY_MINUTES` | `5` | `1`, `2`, `5`, `10`, `15`, `30` | Minutes between gateway checks |
| `DEVICE_SKIP` | - | `wifi`, `disk`, `lock`, `startup` | Sections the computer check leaves out |
| `LINK_ONLINE` | `yes` | `yes`, `no` | `no`: the official list is not asked, nothing is sent out |
| `LINK_BLOCK` | - | `fake-bank.com,bad.net` | Sites that always count as dangerous |
