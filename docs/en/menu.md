# Menu

[Türkçe](../tr/menu.md) | **English**

There are two menus: the setup menu (asks questions) and the command list (`oneshot help`).

## Setup menu

It opens by itself on the first install, and later with `./.oneshot/oneshot setup`. It asks for the language first, then shows the main page:

```
  One Shot Security
  -----------------

  Code
   [x]  1  Opengrep        Finds code flaws: SQL Injection, XSS         All findings
   [x]  2  Gitleaks        Finds passwords and keys left in code
   [x]  3  OSV-Scanner     Finds vulnerable and malicious packages
   [x]  4  Git Hook        Stops commits that contain passwords

  Live Site and Login
   [ ]  5  Shield (WAF)    Filters live requests: SQL Injection, XSS
   [ ]  6  Bot Check       Tells bots from people, Cloudflare Turnstile
   [ ]  7  Login Fields    Checks user name and password length
   [ ]  8  Fail2ban        Bans attacking addresses (needs sudo)

  Checks
   [ ]  9  Gateway Alert   Warns about possible ARP spoofing
   [x] 10  Server Check    Checks SSH, ports, updates and accounts      Runs by hand
   [x] 11  Computer Check  Checks disk, Wi-Fi and screen lock           Checks all
   [x] 12  Link Check      Looks up suspicious links in a list          Official list

  Backup and Maintenance
   [x] 13  Restic          Makes encrypted backups                      No target yet
   [ ] 14  Auto Update     Updates every night, rolls back on failure
   [ ] 15  AI Skills       Instructions for AI assistants
   [x] 16  Logs            What happened, who was blocked               90 days

  Number: Add, set up or remove    A: Add all    Enter: Install    Q: Quit
  >
```

![Main page](../img/setup-en.png)

| Key | What it does |
|---|---|
| Number | Not selected: adds the part and asks its settings. Selected: change the settings, remove it or go back |
| Several numbers: `5 6 7` | Opens them one after another |
| `A` | Adds all |
| Enter | Starts the installation. In a question it keeps the value shown |
| `Q` | Leaves without changing anything |
| `-` | Clears a typed setting (inside a question) |

A part that is not listed cannot be installed on your machine: Git Hook needs a git project, Shield, Bot Check and Login Fields need Docker, Fail2ban needs Debian or Ubuntu, Gateway Alert needs Linux with crontab.

## What each line asks

| Part | Questions | Details |
|---|---|---|
| Opengrep | All findings or clear flaws only | [Usage](usage.md) |
| Gitleaks, OSV-Scanner, Git Hook | No questions, the number adds or removes it | [Usage](usage.md) |
| Shield (WAF) | Where the app runs, its address, block or watch, port, login attempts per minute, rule channel, strictness, proxy in front | [Shield](shield.md) |
| Bot Check | Built-in or Cloudflare Turnstile, the two keys, which pages, how many minutes, exempt addresses | [Login protection](login-protection.md) |
| Login Fields | User name length and characters, password length, address of the login page | [Login protection](login-protection.md) |
| Fail2ban | Failed attempts, time window, length of the ban, allowed addresses, web attackers | [fail2ban](fail2ban.md) |
| Restic | Where backups are written | [Usage](usage.md) |
| Gateway Alert | How often to check the gateway | [Server check](server-check.md) |
| Server Check | Run by itself or not, time, ports opened on purpose, sections left out | [Server check](server-check.md) |
| Computer Check | Sections left out | [Server check](server-check.md#the-admins-computer) |
| Link Check | Ask the official list or not, your own block list | [Server check](server-check.md#suspicious-link) |
| Auto Update, AI Skills | No questions, the number adds or removes it | [Updates](updates.md), [Skills](skills.md) |
| Logs | How many days to keep them, also send to the system log | [Logs](logs.md) |

Shield, Bot Check, Login Fields and Fail2ban show their standard settings first. Press Enter at "Are these settings fine?" to keep them.

Server Check, Computer Check, Link Check and Logs are always selected: they need no installation and only have settings.

If you remove the shield, Bot Check and Login Fields are removed too, because they run inside it.

## Command menu

`./.oneshot/oneshot help` shows all commands, `./.oneshot/oneshot help COMMAND` shows one with examples. Full list: [Usage](usage.md). All settings: [Settings](settings.md)

![Commands](../img/commands-en.png)
