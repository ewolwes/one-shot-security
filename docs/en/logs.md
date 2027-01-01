# Logs

[Türkçe](../tr/kayitlar.md) | **English**

![Where the logs go](../img/logs-en.png)

Everything is in one folder: `.oneshot/monitor/logs`. Only the user who installed it can read the folder.

```bash
./.oneshot/oneshot logs            # recent activity
./.oneshot/oneshot logs report     # blocked and banned addresses
./.oneshot/oneshot logs scan       # output of the last scan
```

## Procedure for each tool

| Tool | File | What is written | When to look |
|---|---|---|---|
| scan, web, verify | `scan/`, `web/`, `verify/` | Findings and summary. The secret itself is not written | Close findings after each run |
| backup, restore | `backup/`, `restore/` | Backup result and verification | Weekly: did the last backup succeed |
| update, install | `update/`, `install/` | Old and new version, reason for a rollback | Weekly if automatic updates are on |
| shield | `shield/access.json` | Each request: time, address, path, status, duration | Daily: rise in 403, 429 and 5xx |
| shield | `shield/error.log`, `audit.json` | Blocked request and rule number | Daily: `logs report` |
| fail2ban | `fail2ban/fail2ban.log` | Bans and unbans | Daily: `logs report` |
| hook, tool, shield, fail2ban, skills | `events.jsonl` | Each command: time, user, result, duration | During an incident |
| password | - | Not logged on purpose | - |

## Retention and growth

- Command logs are kept for 90 days (`ONESHOT_LOG_DAYS`).
- Each shield file rotates at 20 MB and 5 old copies are kept. On a busy site that covers a few days; send them to a central server to keep them longer.
- The operating system rotates `fail2ban.log`.

## Personal data

- Logs contain IP addresses, which are personal data. Do not keep them longer than needed or put them anywhere public.
- The part of an address after `?` is not written to the access log. But the address and the matching part of a blocked request can end up in `error.log` and `audit.json`.
- Hosting providers often have legal retention duties. This toolkit does not meet them on its own, so ask a lawyer.

## Sending logs to a central server

Someone who takes over a server can delete the logs on it. Send a copy to another machine:

1. Answer "Yes" to the system log question in `oneshot setup`. Events also go to syslog with the tag `one-shot-security`.
2. Forward them over TLS with rsyslog or the collector you use.
3. The shield files are JSON; add `access.json` and `audit.json` to the same collector.

## During an attack

1. **Save the evidence:** `./.oneshot/oneshot logs export incident.tar.gz`. A SHA-256 file is written next to it. Copy both to another machine.
2. **Look:** find the address with `logs report`. Does `access.json` show requests from it with status 200?
3. **Stop it:** ban the address, revoke leaked keys, close the vulnerable page with a [temporary rule](updates.md).
4. **Fix it:** repair the flaw, restore from a clean backup, change passwords.
5. **Write it down:** what happened, when it was noticed, what will change.

Based on: [OWASP Logging Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html), [NIST SP 800-92](https://doi.org/10.6028/NIST.SP.800-92), [CISA](https://www.cisa.gov/resources-tools/resources/best-practices-event-logging-and-threat-detection)
