#!/usr/bin/env bash
# Kalkani gercek kapsayiciyla dener. Yalnizca bu makinedeki sahte uygulamaya istek atar.
# shellcheck disable=SC2086
set -uo pipefail
rc=0
# shellcheck source=/dev/null
. "$(dirname "$0")/helper.sh"
U=http://127.0.0.1:8080
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$@"; }
SQLI="id=1' OR '1'='1' UNION SELECT user,pass FROM users-- -"

REPO="$T/yayin"; git init -q "$REPO"; copy_kit "$REPO"; release 90.0.0
K="$T/kit"; git clone -q --branch v90.0.0 "$REPO" "$K" 2>/dev/null
python3 "$ROOT/tests/backend.py" & app=$!
trap 'kill $app; "$K/oneshot" shield stop >/dev/null 2>&1; docker compose -f "$T/ornek/compose.yaml" down -v >/dev/null 2>&1; rm -rf "$T"' EXIT
for _ in $(seq 1 50); do curl -s -o /dev/null http://127.0.0.1:9000/ && break; sleep 0.2; done

export SHIELD_BACKEND=http://localhost:9000
run "$K/install.sh" --yes --with shield --without opengrep,osv-scanner,restic; check "tek komutla kalkan" 0 $rc
unset SHIELD_BACKEND
run "$K/oneshot" shield test; check "shield test komutu" 0 $rc

check "normal sayfa" 200 "$(code "$U/")"
check "Turkce arama" 200 "$(code -G --data-urlencode 'q=Çalışma masası ölçüleri ve fiyatı' "$U/ara")"
check "kesme isaretli ad" 200 "$(code -G --data-urlencode "q=O'Brien" "$U/ara")"
check "JSON kayit" 200 "$(code -H 'Content-Type: application/json' -d '{"ad":"Ayşe","adet":3}' "$U/api/siparis")"
check "PUT ve DELETE" "200 200" "$(code -X PUT -H 'Content-Type: application/json' -d '{"adet":4}' "$U/api/siparis/7") $(code -X DELETE "$U/api/siparis/7")"
check "SQL injection" 403 "$(code -G --data-urlencode "$SQLI" "$U/")"
check "SQL injection (POST)" 403 "$(code --data-urlencode "ad=x'; DROP TABLE users;-- -" "$U/kayit")"
check "XSS" 403 "$(code -G --data-urlencode 'q=<script>alert(document.cookie)</script>' "$U/")"
check "komut enjeksiyonu" 403 "$(code -G --data-urlencode 'host=127.0.0.1; cat /etc/passwd' "$U/")"
check "dosya okuma" 403 "$(code -G --data-urlencode 'f=../../../../etc/passwd' "$U/")"

h="$(curl -s -D - -o /dev/null "$U/" | tr -d '\r' | tr '[:upper:]' '[:lower:]')"
check "oturum cerezi korunuyor" 1 "$(grep 'set-cookie: sid=' <<< "$h" | grep secure | grep httponly | grep -c samesite=lax)"
check "CSRF cerezi okunabilir kaldi" 0 "$(grep 'set-cookie: xsrf' <<< "$h" | grep -c httponly)"
check "nosniff basligi" 1 "$(grep -c '^x-content-type-options: nosniff' <<< "$h")"

sleep 5
n=0; for i in $(seq 1 20); do
  [ "$(code -H "X-Real-IP: 203.0.113.$i" -d "user=u$i&password=cokgizli$i" "$U/login?anahtar=cokgizli")" = 429 ] && n=$((n + 1)); done
check "parola denemeleri sinirli, sahte adres basligi ise yaramaz ($n/20)" evet "$([ "$n" -ge 12 ] && echo evet)"
check "giris siniri diger sayfalari etkilemez" 200 "$(code "$U/")"
n="$(seq 1 400 | xargs -P 40 -I{} curl -s -o /dev/null -w '%{http_code}\n' "$U/?i={}" | grep -c 429)"
check "istek seli sinirli ($n/400)" evet "$([ "$n" -ge 200 ] && echo evet)"
sleep 6; check "sel bitince site acik" 200 "$(code "$U/")"

# --- hiz: kalkanin istek basina ekledigi sure (10 ms araliklarla 50 istek)
sure() { for _ in $(seq 1 50); do curl -s -o /dev/null -w '%{time_total}\n' "$1/"; sleep 0.06; done | sort -n | sed -n 25p; }
d="$(sure http://127.0.0.1:9000)"; s="$(sure "$U")"
ms="$(awk -v a="$d" -v b="$s" 'BEGIN{printf "%.1f", (b-a)*1000}')"
check "kalkan istek basina 20 ms'den az ekler ($ms ms)" evet "$(awk -v m="$ms" 'BEGIN{if (m<20) print "evet"}')"

# --- kayitlar
L="$K/monitor/logs/shield"
check "erisim kaydi gecerli JSON, adres sorgusu yazilmaz" "true 0" "$(tail -n 1 "$L/access.json" | jq -r 'has("client")') $(grep -c anahtar "$L/access.json")"
check "kayitta istek govdesi (parola) yok" 0 "$(grep -rlE 'cokgizli[0-9]' "$L" | wc -l | tr -d ' ')"
run "$K/oneshot" logs report; check "rapor engellenen adresi gosterir" var "$(has '[0-9] 1[0-9.]*$')"
docker run --rm -v "$L:/l:ro" -v "$K/monitor/fail2ban:/f:ro" debian:13 sh -c 'apt-get update -qq && apt-get install -y -qq fail2ban >/dev/null 2>&1; fail2ban-regex /l/error.log /f/web-filter.conf' > "$T/out" 2>&1
n="$(sed -nE 's/^Failregex: ([0-9]+) total.*/\1/p' "$T/out")"; check "fail2ban kalkanin kaydini okuyor (${n:-0} satir)" evet "$([ "${n:-0}" -ge 15 ] && echo evet)"
head -c 21000000 /dev/zero | tr '\0' 'x' >> "$L/access.json"; sleep 35
check "buyuyen kayit donduruldu" evet "$([ -s "$L/access.json.1" ] && [ "$(wc -c < "$L/access.json")" -lt 1000000 ] && echo evet)"

# --- kendi kurali, kanal, guncelleme
printf 'SecRule REQUEST_URI "@beginsWith /eski-eklenti/" "id:10001,phase:1,deny,status:403,log,msg:Gecici-koruma"\n' > "$K/shield/custom/rules-before.conf"
run "$K/oneshot" shield restart; check "ozel kural" "0 403 200" "$rc $(code "$U/eski-eklenti/a") $(code "$U/")"
SHIELD_CHANNEL=current run "$K/oneshot" shield restart
check "yeni kural kanali" "0 403 200" "$rc $(code -G --data-urlencode "$SQLI" "$U/") $(code -G --data-urlencode 'q=Çalışma masası ölçüleri' "$U/ara")"
check "kanal hatirlandi" 1 "$(grep -c '^SHIELD_CHANNEL=current$' "$K/settings.conf")"
release 90.1.0; run "$K/oneshot" update --yes; check "kalkan acikken guncelleme" "0 403" "$rc $(code "$U/eski-eklenti/a")"
printf 'bozuk_ayar;\n' >> "$REPO/shield/limits.conf"; release 90.2.0
run "$K/oneshot" update --yes; check "kalkani bozan surum geri alinir" "2 90.1.0" "$rc $(cat "$K/VERSION")"
check "geri donuste site ve koruma acik" "200 403" "$(code "$U/") $(code -G --data-urlencode "$SQLI" "$U/")"
SHIELD_MODE=DetectionOnly run "$K/oneshot" shield restart; check "izleme modu engellemez" 200 "$(code -G --data-urlencode "$SQLI" "$U/")"

# --- bot kontrolu ve giris alanlari
sayfa() { code -H 'Accept: text/html' "$@"; }
coz() { # kontrol sayfasindaki isi tarayici gibi cozer, gecis cerezini yazar
  local is; is="$(curl -s -H 'Accept: text/html' "$U/login" | grep -oE '[0-9]{10}\.[0-9a-f]{64}' | head -n 1)"
  python3 -I -c '
import hashlib, sys
n = 0
while not hashlib.sha256(f"{sys.argv[1]}.{n}".encode()).hexdigest().startswith("0000"): n += 1
print(f"{sys.argv[1]}.{n}")' "$is"
}
gec() { curl -s -D - -o /dev/null --data "$1" "$U/.oneshot/verify" | tr -d '\r' | sed -nE 's/^[Ss]et-[Cc]ookie: (oss_check=[^;]*).*/\1/p'; }
export SHIELD_MODE=On SHIELD_LOGIN_RATE=6000
SHIELD_BACKEND=http://localhost:9000 run "$K/install.sh" --yes --with bot-check,login-guard; check "bot kontrolu ve giris alanlari kurulumu" 0 $rc
run "$K/oneshot" shield test; check "shield test bot kontrolunu de dener" "0 var" "$rc $(has 'Bot kontrolu giris')"
check "giris sayfasi kontrol ister, diger sayfalar acik" "403 200 200" "$(sayfa "$U/login") $(sayfa "$U/") $(code "$U/login.css")"
check "cerezsiz form gecemez" 403 "$(code -d 'username=ayse&password=uzunparola' "$U/login")"
is="$(coz)"; C="$(gec "$is")"
check "cozulen kontrol gecis verir" "200 200" "$(sayfa -b "$C" "$U/login") $(code -b "$C" -d 'username=ayse&password=uzunparola' "$U/login")"
check "yanlis cevap ve sahte cerez gecmez" " 403 403" "$(gec "${is%.*}.1") $(sayfa -b "${C}0" "$U/login") $(sayfa -b "oss_check=9999999999.$(printf 'a%.0s' $(seq 64))" "$U/login")"
check "is imzasi cerez yerine gecmez" 403 "$(sayfa -b "oss_check=${is%.*}" "$U/login")"
giris() { code -b "$C" "$@" "$U/login"; }
check "kisa ad ve kisa parola reddedilir" "422 422" "$(giris -d 'username=ab&password=uzunparola') $(giris -d 'username=ayse&password=gzl7xq')"
check "uzun parola ve yasak karakter reddedilir" "422 422" "$(giris -d "username=ayse&password=$(printf 'x%.0s' $(seq 129))") $(giris --data-urlencode 'username=a b' -d 'password=uzunparola')"
check "Turkce harfli 8 karakter gecer" 200 "$(giris -d username=ayse --data-urlencode 'password=şğüöçıİŞ')"
check "JSON giris de denetlenir" "422 200" "$(giris -H 'Content-Type: application/json' -d '{"user":{"email":"a@b.co","password":"gzl7xq"}}') $(giris -H 'Content-Type: application/json' -d '{"email":"a@b.co","password":"uzunparola"}')"
check "gecis cerezi WAF'i atlatmaz" 403 "$(code -b "$C" -G --data-urlencode "$SQLI" "$U/")"
check "reddedilen parola kayda gecmez" 0 "$(grep -rl gzl7xq "$K/monitor/logs" | wc -l | tr -d ' ')"
CHECK_SCOPE=all CHECK_SKIP=/api/ run "$K/oneshot" shield restart
check "butun sayfalar: kontrol ve muaf adres" "0 403 200" "$rc $(sayfa "$U/") $(code "$U/api/siparis")"
run "$K/oneshot" shield test; check "butun sayfalarda shield test" 0 $rc

# Cloudflare'in resmi deneme anahtarlari: biri hep gecirir, biri hep reddeder.
export CHECK_SCOPE=login TURNSTILE_SITEKEY=1x00000000000000000000AA
TURNSTILE_SECRET=1x0000000000000000000000000000000AA run "$K/oneshot" shield restart
C="$(gec XXXX.DUMMY.TOKEN.XXXX)"; check "Turnstile gecirir" 200 "$(sayfa -b "$C" "$U/login")"
TURNSTILE_SECRET=2x0000000000000000000000000000000AA run "$K/oneshot" shield restart
check "Turnstile reddeder" "" "$(gec XXXX.DUMMY.TOKEN.XXXX)"
unset TURNSTILE_SITEKEY SHIELD_LOGIN_RATE SHIELD_MODE CHECK_SCOPE
run "$K/install.sh" --yes --without bot-check,login-guard; check "parca cikarilinca giris acik" "0 200" "$rc $(sayfa "$U/login")"

# --- ornek guvenli kurulum (examples/secure-stack): kalkan uygulamanin Docker agina girer
cp -R "$ROOT/examples/secure-stack" "$T/ornek"; echo "test-$RANDOM" > "$T/ornek/db_password.txt"; chmod 644 "$T/ornek/db_password.txt"
ornek() { docker compose -f "$T/ornek/compose.yaml" "$@"; }
run ornek up -d --wait; check "ornek kurulum basliyor" 0 $rc
check "ornek hicbir port acmaz" 0 "$(ornek ps --format '{{.Ports}}' | grep -c -- '->')"
ornek exec -T app nc -z -w 3 db 5432; check "uygulama veritabanina ulasir" 0 $?
ornek exec -T db wget -q -T 4 -O /dev/null http://example.com 2>/dev/null; check "veritabani internete cikamaz" 1 $?
SHIELD_MODE=On SHIELD_NETWORK=secure-stack_front run "$K/oneshot" shield http://app:8080
check "kalkan Docker agindaki uygulamayi korur" "0 200 403" "$rc $(code "$U/") $(code -G --data-urlencode "$SQLI" "$U/")"
run "$K/install.sh" --uninstall; check "kaldirma" "0 000" "$rc $(code "$U/")"
finish
