# Attack table

[Türkçe](../tr/saldirilar.md) | **English**

![25 attacks](../img/map-en.png)

The scan finds problems, you fix them. Rows with `shield` apply while the [shield](shield.md) is running.

| Attack | What is done | Remaining risk |
|---|---|---|
| SQL Injection | `scan` checks the code, `shield` filters requests | A WAF misses some patterns, fix the code |
| XSS | `scan` checks, `shield` filters, `web` audits CSP | Same |
| Command Injection | `scan` checks, `shield` filters | Same |
| CSRF | `scan` looks for disabled protection, `shield` adds SameSite to cookies | The app must check tokens |
| Session Hijacking | `scan` and `web` look for weak cookies, `shield` adds Secure and HttpOnly | Malware on a device can still steal cookies |
| IDOR | `scan` flags suspicious patterns | Test access control by hand |
| Man-in-the-Middle | `scan` looks for disabled TLS checks, `web` for missing HSTS | You install the certificate |
| Evil Twin Wi-Fi | `device` finds computers that join open networks by themselves, checklist | Does not detect the fake network |
| DNS Spoofing | `web` audits DNSSEC and CAA | You enable them at your domain registrar |
| DDoS | `shield` limits the rate per address | Large attacks need a CDN |
| ARP Spoofing | `gateway` reports a change of the gateway's hardware address, checklist | Does not stop it. On a VPS the provider protects the network, in an office the switch |
| Packet Sniffing | `web` checks the https redirect, checklist | You protect the local network |
| Phishing | `web` audits SPF and DMARC, checklist | Only reduces fake mail sent in your name |
| Spear Phishing | Same | Needs human attention |
| Smishing | `link` looks up the link in an official list of malicious addresses, [team policy](team-policy.md) | A new fake site may not be listed yet |
| Pretexting | [Team policy](team-policy.md), checklist | No program can stop it |
| Baiting | Checklist | No program can stop it |
| Tailgating | `device` checks the screen lock and disk encryption, checklist | The door needs physical measures |
| Ransomware | `backup` makes encrypted, verified backups, checklist | Does not prevent infection, allows recovery |
| Trojan | `scan` finds known malicious packages, checklist | Does not know brand new malware |
| Keylogger | `server` finds altered SSH and PAM files, `device` lists programs that start by themselves | Misses well-hidden malware and devices plugged in between. Two-step login is needed |
| Brute Force | `shield` limits web logins, `fail2ban` bans SSH guessers, `scan` looks for weak password hashing, the bot check filters bots | The app also needs account lockout |
| Credential Stuffing | `password` finds leaked passwords, `shield` limits, the bot check filters bots | Attacks from many addresses need two-step login |
| Password Spraying | `shield` limits, the bot check filters bots | Same |
| Vulnerability Scanning | `shield` blocks probing requests, `fail2ban` bans repeat offenders | A bot with a new address tries again, fix the flaw |

For attacks no program can stop: [Checklist](checklist.md)
