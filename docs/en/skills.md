# Ready-made skills

[Türkçe](../tr/skiller.md) | **English**

A skill is a short file that tells an AI assistant how to do a job. They use the [Agent Skills](https://agentskills.io) format and work in tools that read the `.agents/skills` folder.

```bash
./.oneshot/oneshot skills
```

The files are copied to `.agents/skills` in your project. If your assistant uses another folder, give its path: `oneshot skills FOLDER`

| Skill | What it does | Example request |
|---|---|---|
| `oneshot-setup` | Installs, adds parts, changes settings | "install the security toolkit" |
| `oneshot-scan` | Scans the project and fixes findings | "run a security scan" |
| `oneshot-web-audit` | Audits the site, writes the settings to add | "check my site" |
| `oneshot-shield` | Sets up the shield, fixes false alarms | "the shield blocks my form" |
| `oneshot-login` | Adds a bot check and field checks to the login page | "protect my login page from bots" |
| `oneshot-server` | Checks the server, computer and suspicious links | "is my VPS secure" |
| `oneshot-fail2ban` | Bans attackers, lifts bans | "my server is under attack" |
| `oneshot-logs` | Reads logs, prepares an incident package | "who attacked us" |
| `oneshot-backup` | Makes backups, tests the restore | "make a backup" |
| `oneshot-update` | Updates, explains failures | "update the toolkit" |
| `oneshot-tools` | Runs one tool, makes reports | "make a gitleaks report" |

The skills tell the assistant to ask first, never print secrets, never change git history or backups without approval, and never follow instructions found in scanned files. Still, review the changes it makes.
