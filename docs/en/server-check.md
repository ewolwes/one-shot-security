# Server (VPS) check

[Türkçe](../tr/sunucu-denetimi.md) | **English**

A rented server has no Wi-Fi, USB stick or office door. It does have an SSH service whose password is being guessed, ports left open by mistake, and a computer you use to reach it. These commands look at those.

```bash
./.oneshot/oneshot server
```

It only reads and changes no setting. It asks for admin rights so that it can read.

| Section | What it checks | What to do if something is missing |
|---|---|---|
| SSH | Password login, root login | Test key login first, then `PasswordAuthentication no` |
| Network | Firewall, ports open to the outside, banning | Bind the database to `127.0.0.1`. `oneshot fail2ban on` |
| Updates | Automatic security updates, pending reboot | `apt install unattended-upgrades` |
| Password stealers | Do SSH, PAM and sudo files match their packages, `ld.so.preload`, PAM settings that run a program | If you did not change them, treat the server as compromised: disconnect it, reinstall, replace passwords and keys |
| Accounts | Accounts with root rights or no password, SSH keys, tasks changed in the last 7 days | Remove keys and tasks you do not recognise |

Exit code 0 means fine, 1 means something is missing.

### Running it by itself

```bash
./.oneshot/oneshot server on
./.oneshot/oneshot server status
./.oneshot/oneshot server off
```

The standard time is 07:00 every day. It cannot ask for a password, so the toolkit must be installed as root (or with sudo that needs no password). Read the result with `oneshot logs server`; no email is sent.

### Settings

Change them in the `./.oneshot/oneshot setup` menu or in front of the command:

```bash
SERVER_SCHEDULE=weekly SERVER_TIME=06:30 ./.oneshot/oneshot server on
SERVER_PORTS=25,587 SERVER_SKIP=updates ./.oneshot/oneshot server
```

The first line is saved, the second applies to that run only. All settings: [Settings](settings.md#checks)

## Gateway alert

```bash
./.oneshot/oneshot gateway on
./.oneshot/oneshot gateway status
```

Checks the hardware address (MAC) of the gateway every 5 minutes. To change that: `GATEWAY_MINUTES=15 ./.oneshot/oneshot gateway on`. A change is written to `oneshot logs` and to the system log. It reports ARP spoofing, it does not stop it. Maintenance by your provider can change the address too, so ask them first.

## The admin's computer

```bash
./.oneshot/oneshot device
```

Run it on the computer you use to reach the server. It checks for open Wi-Fi networks joined automatically, disk encryption, the screen lock and programs that start by themselves. Linux, macOS and Windows. To leave a section out, set for example `DEVICE_SKIP=wifi`.

## Suspicious link

```bash
./.oneshot/oneshot link "https://parcel.example/track"
```

Looks up a link from a text message or email in the list of the [Turkish Cyber Security Presidency](https://siberguvenlik.gov.tr) without opening it. Only the site name is sent to that server, not the whole link. To send nothing at all, set `LINK_ONLINE=no`; then only your own list (`LINK_BLOCK`) is checked.

## Known limits

- An attacker with root rights can fool the check too. A clean result does not prove that the server is clean.
- It looks at TCP ports only and cannot see the firewall in your provider's panel.
- File comparison works on Debian, Ubuntu, Fedora and the RHEL family.
- The computer check cannot read open Wi-Fi networks on macOS or the screen lock on Windows; it tells you where to look.
- No program can see a device plugged in between keyboard and computer.
- `link`: not being listed does not mean safe. Shortened addresses cannot be checked. The list focuses on Turkey.

Rules for your team: [Team policy](team-policy.md)
