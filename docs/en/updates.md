# Updates

[Türkçe](../tr/guncelleme.md) | **English**

![How new rules and versions reach you](../img/update-en.png)

| What you want | Command |
|---|---|
| Is there a new version | `./.oneshot/oneshot update --check` |
| Update | `./.oneshot/oneshot update` |
| Every night, by itself | `./.oneshot/oneshot autoupdate on` |
| When it was updated | `./.oneshot/oneshot logs update` |

Tools and shield rules are renewed together. If a hash does not match, a tool does not start or the shield does not block the sample attack, it returns to the old version by itself. Your settings and `shield/custom/` are kept. fail2ban is updated by the operating system.

Automatic updates are off by default: they are convenient, but they mean trusting new releases of this repository without asking.

## How ModSecurity and OWASP CRS learn about new attacks

| Channel | What you get | For whom |
|---|---|---|
| `lts` (standard) | Fixes for flaws and bypasses, every three months; urgent ones at once | Most sites |
| `current` | The same plus new attack rules | Those who can watch the logs |

To switch: `SHIELD_CHANNEL=current ./.oneshot/oneshot shield restart`. According to its publisher, CRS 4.25 LTS is supported [until the third quarter of 2027](https://coreruleset.org/20260321/announcing-crs-v4-25-lts/); this repository has to move to a new LTS before then.

Every Tuesday this repository looks for new versions. Those at least 7 days old go through all tests and are published after a human approves them. The wait exists because most compromised releases are noticed in the first days.

## A new flaw is out and there is no fix yet

1. Close the affected page for now. In `.oneshot/shield/custom/rules-before.conf`:

```
SecRule REQUEST_URI "@beginsWith /old-plugin/" "id:10001,phase:1,deny,status:403,log,msg:Temporary-block"
```

2. Run `./.oneshot/oneshot shield restart`, then `shield test`.
3. Install the fix for your app when it arrives, and delete the temporary rule.

A WAF buys time. It does not repair the flaw.

## Maintaining this repository

- `.github/workflows/guncelle.yml` finds versions, tests them and opens a pull request. It needs **Actions > General > Allow GitHub Actions to create and approve pull requests** in the repository settings.
- For an urgent security fix, start the workflow by hand with `min_age` set to `0`.
- When `VERSION` changes and the tests pass, the release is published automatically.
