# Secure system guide

[Türkçe](../tr/guvenli-sistem.md) | **English**

![Secure system](../img/secure-en.png)

Work through it in order. Each layer is there to catch what the one before it missed.

## 1. Separate the Docker networks

| Network | Who is in it | Internet access |
|---|---|---|
| `front` | Shield and app | Yes |
| `data` (`internal: true`) | App and database | No |

This way the shield cannot see the database, and the database cannot send data out. Working example: [examples/secure-stack](../../examples/secure-stack/compose.yaml)

```bash
cp -R .oneshot/examples/secure-stack secure && cd secure
head -c 24 /dev/urandom | base64 > db_password.txt && chmod 644 db_password.txt
docker compose up -d --wait
cd ..
SHIELD_NETWORK=secure-stack_front ./.oneshot/oneshot shield http://app:8080
./.oneshot/oneshot shield test
```

Replace the `app` image in the example with your own.

## 2. Restrict the containers

| Setting | Why |
|---|---|
| No `ports:` | App and database are reachable only from the inner network |
| A non-root user | A compromised app can do less |
| `cap_drop: [ALL]`, `no-new-privileges` | Makes privilege escalation harder |
| `read_only: true` | An attacker cannot drop files |
| `mem_limit`, `pids_limit` | One container cannot freeze the server |
| `secrets:` | The password is not in an environment variable or the image |
| Do not mount `docker.sock` | With it, a container can control the whole server |

The example uses version tags to stay simple. In production pin images by digest: `image:tag@sha256:...`

> [!WARNING]
> A port that Docker opens with `ports:` bypasses `ufw` rules. If only the server itself needs it, write `127.0.0.1:8080:8080`.

## 3. Harden the server

- [ ] Only ports 80, 443 and SSH are open to the internet.
- [ ] Test key login for SSH first, then set `PasswordAuthentication no`.
- [ ] Security updates are automatic (Debian and Ubuntu: `unattended-upgrades`).
- [ ] `./.oneshot/oneshot fail2ban on` is running.
- [ ] `./.oneshot/oneshot server` shows nothing missing: [Server check](server-check.md)
- [ ] Admin panels open only through a VPN.

## 4. Put HTTPS in front

Use Caddy, Traefik or Cloudflare. Tell the shield the address of the proxy: `SHIELD_TRUSTED_PROXY`. Then audit with `./.oneshot/oneshot web https://example.com`.

## 5. Write safe code

| Attack | Wrong | Right |
|---|---|---|
| SQL Injection | `"... WHERE id=" + id` | `execute("... WHERE id=%s", (id,))` |
| XSS | `innerHTML = text` | `textContent = text` |
| Command Injection | `os.system("ping " + host)` | `subprocess.run(["ping", "--", host])` |
| IDOR | `WHERE id = ?` | `WHERE id = ? AND owner = ?` |

The app's database account should reach only its own tables and not be an administrator.

## 6. Back up, and test it

Keep backups on another machine, with one copy disconnected. Try `oneshot restore` every three months.

## 7. Watch and update

Look at `oneshot logs report` every day ([Logs](logs.md)) and keep the toolkit current ([Updates](updates.md)).

## OWASP Top 10:2025 mapping

| Risk | In this toolkit | Your part |
|---|---|---|
| A01 Broken Access Control | `scan` flags suspicious patterns | Check the owner of the record in every query |
| A02 Security Misconfiguration | `web`, `shield` | Delete sample accounts, hide error details |
| A03 Software Supply Chain Failures | `scan`, `verify`, pinned hashes | Use lock files, wait a few days before new releases |
| A04 Cryptographic Failures | `scan`, `web`, `backup` | HTTPS, Argon2id or bcrypt for passwords |
| A05 Injection | `scan`, `shield` | Parameterised queries, output escaping |
| A06 Insecure Design | - | Before coding, ask who could misuse this and how |
| A07 Authentication Failures | `password`, `shield`, `fail2ban` | Two-step login, account lockout |
| A08 Software or Data Integrity Failures | `verify`, `update` | Reject unsigned updates and untrusted serialised data |
| A09 Security Logging and Alerting Failures | `logs` | Send logs to another machine, set up alerts |
| A10 Mishandling of Exceptional Conditions | - | Fail closed: if a check breaks, deny access |

Based on: [OWASP Docker Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html), [OWASP Top 10:2025](https://owasp.org/Top10/2025/), [Docker: packet filtering](https://docs.docker.com/engine/network/packet-filtering-firewalls/)
