# fail2ban

[Türkçe](../tr/fail2ban.md) | **English**

It drops addresses that attack again and again at the firewall. It is for Debian and Ubuntu servers and needs admin rights.

| Protection | What it watches | When it bans |
|---|---|---|
| `sshd` | SSH login log | 5 failed attempts in 10 minutes |
| `oneshot-web` | Requests blocked by the shield | 10 blocked requests in 10 minutes |

```bash
./.oneshot/oneshot fail2ban on                                   # standard settings
F2B_MAXRETRY=3 F2B_BANTIME=1h ./.oneshot/oneshot fail2ban on     # stricter
F2B_WEB=yes ./.oneshot/oneshot fail2ban on                       # also ban web attackers
./.oneshot/oneshot fail2ban test
```

## Settings

| Setting | Standard | Meaning |
|---|---|---|
| `F2B_MAXRETRY` | `5` | Failed SSH attempts before a ban |
| `F2B_FINDTIME` | `10m` | Time window for counting attempts |
| `F2B_BANTIME` | `10m` | First ban. Grows for repeat offenders, up to 1 week |
| `F2B_ALLOW` | - | Addresses that are never banned, separated by commas |
| `F2B_WEB` | `no` | Also ban attackers of the shield |

## Do not lock yourself out

- The address you are connected from is allowed automatically. If your address changes, log in to SSH with a key.
- Keep your SSH session open during setup and test with a second one.
- If you are locked out, use your provider's web console: `./.oneshot/oneshot fail2ban unban ADDRESS`

## Files

The templates are in `monitor/fail2ban/` and are written to `/etc/fail2ban/`. Your own fail2ban files are not overwritten. `fail2ban off` removes only the files of this toolkit.

## Good to know

- **CVE-2026-109786:** with a crafted username an attacker could get someone else's address banned. On 2 January 2027 the distribution packages had no fix yet, so this toolkit adds the fix itself and tests it.
- Behind a CDN such as Cloudflare the web ban has no effect, because connections come from the CDN. Ban in the CDN panel instead.
- It does not stop attacks from many addresses on its own. The real fix is to turn off SSH passwords and use keys.
