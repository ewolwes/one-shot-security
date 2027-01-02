# Shield

[Türkçe](../tr/kalkan.md) | **English**

![How the shield filters a request](../img/shield-en.png)

The shield is a web application firewall (WAF) in front of your app: ModSecurity with the OWASP CRS rules. It needs Docker.

```bash
./.oneshot/oneshot shield http://localhost:3000
./.oneshot/oneshot shield test
```

## If your app runs in Docker

This is the safest way: the port of your app is never opened to the outside, and the shield joins its network.

```bash
SHIELD_NETWORK=project_default ./.oneshot/oneshot shield http://app:3000
```

Network names: `docker network ls`. If the app runs directly on Linux and listens only on `127.0.0.1`, the shield cannot reach it; let it listen on `172.17.0.1`.

## Settings

Change them with `oneshot setup`, or write them in front of the command. They are remembered.

| Setting | Standard | Meaning |
|---|---|---|
| `SHIELD_MODE` | `On` | `DetectionOnly`: logs without blocking. Rate limits still apply |
| `SHIELD_PORT` | `8080` | Port that visitors use |
| `SHIELD_BIND` | `127.0.0.1` | Listening address |
| `SHIELD_LOGIN_RATE` | `10` | Login attempts per address per minute |
| `SHIELD_CHANNEL` | `lts` | `current`: also gets new attack rules |
| `SHIELD_PARANOIA` | `1` | 1-4. Higher is stricter, with more false alarms |
| `SHIELD_NETWORK` | `-` | Docker network of your app |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | Address of the HTTPS proxy in front |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | Header in which the proxy writes the visitor address |

Bot check and field checks for your login page: [Login protection](login-protection.md)

## Going live

1. Start with `SHIELD_MODE=DetectionOnly` and watch `oneshot logs shield` for a few days.
2. Fix false alarms, then run `SHIELD_MODE=On ./.oneshot/oneshot shield restart`.
3. Put a proxy that provides HTTPS in front (Caddy, Traefik, Cloudflare) and set `SHIELD_TRUSTED_PROXY`. Without it, all visitors count as one address.
4. Close your app's own port to the internet, or the shield can be bypassed.

## False alarms

Find the rule number in the log. In `.oneshot/shield/custom/rules-before.conf`, switch off only that rule, only for that field:

```
SecRule REQUEST_URI "@beginsWith /blog/save" "id:10100,phase:1,pass,nolog,ctl:ruleRemoveTargetById=941100;ARGS:body"
```

Then run `shield restart` and `shield test`. Give your own rules numbers from 10000 to 99999. Updates leave the `custom` folder alone.

## Known limits

- On macOS and Windows, Docker Desktop may show all visitors as one address.
- Cookies are set to `SameSite=Lax`. If you use cross-site login, change it in `shield/custom/nginx.conf`.
- DDoS attacks that fill your bandwidth need a CDN.
