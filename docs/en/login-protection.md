# Login protection

[Türkçe](../tr/giris-koruma.md) | **English**

![Which checks a login request passes](../img/login-en.png)

It has two parts and runs inside the [shield](shield.md). You do not need to change the code of your app.

```bash
./.oneshot/oneshot setup        # choose Bot Check and Login Fields
./.oneshot/oneshot shield test
```

## Bot Check

A visitor who opens the login page sees a short check and is then not asked again for 60 minutes. A login request that has not passed the check never reaches your app.

| Method | Account | What it stops |
|---|---|---|
| Built-in (standard) | Not needed | Simple bots that do not run JavaScript |
| Cloudflare Turnstile | Free Cloudflare account | Most bots that pretend to be a browser |

### Setting up Cloudflare Turnstile

1. Open Turnstile in the [Cloudflare dashboard](https://dash.cloudflare.com/?to=/:account/turnstile) and choose **Add widget**.
2. Add your domain. Your site does not have to be behind Cloudflare.
3. Enter the Site Key and Secret Key when setup asks for them.

![Bot Check questions](../img/setup-bot-en.png)

The Secret Key is hidden while you type and is stored only in `.oneshot/settings.conf` and `.oneshot/shield/run/`. Git ignores this folder.

| Setting | Standard | Meaning |
|---|---|---|
| `CHECK_SCOPE` | `login` | `all`: every page |
| `CHECK_MINUTES` | `60` | Minutes before a visitor is checked again |
| `CHECK_SKIP` | - | Addresses that are never checked: `/api/,/webhook` |
| `SHIELD_LOGIN_PATHS` | `login,signin,sign-in,logon,signup,register,giris` | Words in the address of your login and sign-up pages |

> [!WARNING]
> `CHECK_SCOPE=all` also stops search engines, mobile apps and API clients. Exempt their addresses with `CHECK_SKIP`.

## Login Fields

The user name and password in a login or sign-up request are checked before they reach your app. A request that does not fit gets status 422 and a page that explains why.

| Setting | Standard | Meaning |
|---|---|---|
| `LOGIN_USER_LENGTH` | `3-64` | Shortest and longest user name |
| `LOGIN_USER_CHARS` | `ascii` | Letters, digits and `. _ @ + -`. `any`: any letters and spaces |
| `LOGIN_PASS_LENGTH` | `8-128` | Shortest and longest password. Character types are not limited |

- Fields are recognised by name: `username`, `user`, `login`, `email`, `password`, `pwd` and similar. JSON is checked too.
- A rejected password is not written to the logs.
- If you have members with passwords shorter than 8 characters, lower the minimum, or they cannot log in.

## Do this in your app too

The shield is the first door, not the only one.

- Store passwords with Argon2id or bcrypt.
- On a failed attempt say "Wrong user name or password", not which one was wrong.
- Add two-step login.
- Repeat the same length check in your server code.

## Known limits

- No bot check stops every bot.
- Visitors with JavaScript turned off cannot pass the check.
- The site must use HTTPS (except `localhost`), or the pass cookie is not saved.
- The pass is tied to the visitor's address. A phone that changes network is checked again, and a form sent at that moment has to be filled in again.
- The address of a proxy in front must be set with `SHIELD_TRUSTED_PROXY`.
- With `SHIELD_MODE=DetectionOnly` neither part blocks anything.
- If Cloudflare cannot be reached, the Turnstile check does not let anyone through.
