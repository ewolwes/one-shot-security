#!/usr/bin/env bash
# Kalkani gercek kapsayiciyla dener. Yalnizca kendi makinenizdeki sahte uygulamaya istek atar.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
U="http://127.0.0.1:${SHIELD_PORT:-8080}"
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then pass=$((pass+1)); printf 'ok    %s\n' "$1"
  else fail=$((fail+1)); printf 'HATA  %s (beklenen %s, gelen %s)\n' "$1" "$2" "$3"; fi; }
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$@"; }

python3 "$ROOT/tests/backend.py" & app=$!
trap 'kill $app; "$ROOT/oneshot" shield stop >/dev/null 2>&1' EXIT
for _ in $(seq 1 50); do curl -s -o /dev/null http://127.0.0.1:9000/ && break; sleep 0.2; done
if ! "$ROOT/oneshot" shield http://localhost:9000; then
  BACKEND=x docker compose -f "$ROOT/shield/compose.yaml" logs | tail -n 60; exit 1
fi

check "normal sayfa" 200 "$(code "$U/")"
check "Turkce arama" 200 "$(code -G --data-urlencode 'q=Çalışma masası ölçüleri ve fiyatı' "$U/ara")"
check "kesme isaretli ad" 200 "$(code -G --data-urlencode "q=O'Brien" "$U/ara")"
check "JSON kayit" 200 "$(code -H 'Content-Type: application/json' -d '{"ad":"Ayşe","adet":3}' "$U/api/siparis")"
check "PUT" 200 "$(code -X PUT -H 'Content-Type: application/json' -d '{"adet":4}' "$U/api/siparis/7")"
check "DELETE" 200 "$(code -X DELETE "$U/api/siparis/7")"

check "SQL injection engellendi" 403 "$(code -G --data-urlencode "id=1' OR '1'='1' UNION SELECT user,pass FROM users-- -" "$U/")"
check "SQL injection (POST) engellendi" 403 "$(code --data-urlencode "ad=x'; DROP TABLE users;-- -" "$U/kayit")"
check "XSS engellendi" 403 "$(code -G --data-urlencode 'q=<script>alert(document.cookie)</script>' "$U/")"
check "komut enjeksiyonu engellendi" 403 "$(code -G --data-urlencode 'host=127.0.0.1; cat /etc/passwd' "$U/")"
check "dosya okuma engellendi" 403 "$(code -G --data-urlencode 'f=../../../../etc/passwd' "$U/")"

h="$(curl -s -D - -o /dev/null "$U/" | tr -d '\r')"
sid="$(printf '%s\n' "$h" | grep -i 'set-cookie: sid=' | tr '[:upper:]' '[:lower:]')"
x="$(printf '%s\n' "$h" | grep -i 'set-cookie: XSRF' | tr '[:upper:]' '[:lower:]')"
for f in secure httponly samesite=lax; do
  check "oturum cerezi $f" 1 "$(printf '%s' "$sid" | grep -c "$f")"; done
check "CSRF cerezi okunabilir kaldi" 0 "$(printf '%s' "$x" | grep -c httponly)"
check "nosniff basligi" 1 "$(printf '%s\n' "$h" | grep -ci '^x-content-type-options: nosniff')"

sleep 5
n=0; for i in $(seq 1 20); do
  [ "$(code -H "X-Real-IP: 203.0.113.$i" -H "X-Forwarded-For: 203.0.113.$i" -d "user=u$i&password=cokgizli$i" "$U/login")" = 429 ] && n=$((n+1)); done
check "parola denemeleri sinirlandi, sahte IP basligi ise yaramadi ($n/20)" evet "$([ "$n" -ge 12 ] && echo evet || echo hayir)"
check "giris siniri diger sayfalari etkilemez" 200 "$(code "$U/")"
n="$(seq 1 400 | xargs -P 40 -I{} curl -s -o /dev/null -w '%{http_code}\n' "$U/?i={}" | grep -c 429)"
check "istek seli sinirlandi ($n/400)" evet "$([ "$n" -ge 200 ] && echo evet || echo hayir)"
sleep 6
check "sel bitince site acik" 200 "$(code "$U/")"
logs="$(BACKEND=x docker compose -f "$ROOT/shield/compose.yaml" logs 2>&1)"
check "gunlukte parola yok" 0 "$(printf '%s' "$logs" | grep -c cokgizli)"

printf '\n%s gecti, %s kaldi\n' "$pass" "$fail"
[ "$fail" = 0 ]
