# Shield

[Türkçe](../tr/kalkan.md) | **English**

> [!CAUTION]
> The filtering tests passed with the same image and settings (21/21), but starting it with Docker has not been tested yet. Do not use it in production until that passes too.

![How the shield filters a request](../img/shield-en.png)

The shield is a web application firewall (WAF) that runs in front of your app. It needs Docker.

```bash
./.oneshot/oneshot shield http://localhost:3000
```

It opens on `http://127.0.0.1:8080` and forwards filtered requests to your app.

## Settings

Set them as environment variables. Example: `SHIELD_MODE=DetectionOnly ./.oneshot/oneshot shield http://localhost:3000`

| Variable | Default | Meaning |
|---|---|---|
| `SHIELD_MODE` | `On` | `DetectionOnly` makes the WAF log without blocking; rate limits still apply |
| `SHIELD_BIND` | `127.0.0.1` | Listening address |
| `SHIELD_PORT` | `8080` | Listening port |
| `SHIELD_PARANOIA` | `1` | From 1 to 4. Higher is stricter, with more false alarms |
| `SHIELD_TRUSTED_PROXY` | `127.0.0.1` | Address of the proxy in front of the shield |
| `SHIELD_REAL_IP_HEADER` | `X-Real-IP` | Header in which that proxy writes the visitor address |

## Going live

1. Start with `SHIELD_MODE=DetectionOnly` and watch the logs for a few days.
2. Switch to `On` when there are no false alarms.
3. Put a proxy that provides HTTPS in front: Caddy, Traefik or Cloudflare.
4. Set `SHIELD_TRUSTED_PROXY`. Without it, all visitors count as one address and are limited together.
5. Close your app's own port to the internet, or the shield can be bypassed.

## Known limits

- On macOS and Windows, Docker Desktop may show all visitors as one address.
- Cookies are set to `SameSite=Lax`. If you use cross-site login, edit `shield/limits.conf`.
- It does not stop DDoS attacks that fill your bandwidth. You need a CDN for that.
