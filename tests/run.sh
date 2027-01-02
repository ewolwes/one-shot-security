#!/usr/bin/env bash
# Uctan uca test: kurulum, tarama, kanca, yedek, guncelleme, sorular. Docker ve sudo istemez.
# shellcheck disable=SC2086,SC2016,SC2013
set -uo pipefail
rc=0
# shellcheck source=/dev/null
. "$(dirname "$0")/helper.sh"
trap 'rm -rf "$T"' EXIT
# Sahte anahtar calisma aninda uretilir; depoda gizli bilgiye benzer metin durmaz.
secret="ghp_$(head -c 4000 /dev/urandom | LC_ALL=C tr -dc 'A-Za-z0-9' | cut -c1-36)"

# --- kurulum
P="$T/p/proje"; K="$P/.oneshot"; git init -q "$P"; copy_kit "$K"
run "$K/install.sh" --yes; check "kurulum" 0 $rc
check "logo yazildi" var "$(has '#### #  # ####    #### #  # #### #####')"
check "proje git durumu temiz" "" "$(git -C "$P" status --porcelain)"
run "$K/oneshot" verify; check "araclar saglam" 0 $rc
start="$(date +%s)"; run "$K/install.sh" --yes; check "ikinci kurulum" 0 $rc
check "degismeyen arac yeniden indirilmez (20 sn alti)" evet "$([ $(($(date +%s) - start)) -lt 20 ] && echo evet || echo hayir)"

# --- kanca
printf 'x = 1\n' > "$P/a.py"; git -C "$P" add a.py
run git -C "$P" commit -m temiz; check "temiz commit gecer" 0 $rc
printf 'token = "%s"\n' "$secret" > "$P/b.py"; git -C "$P" add b.py
run git -C "$P" commit -m gizli; check "gizli bilgili commit durur" 1 $rc
git -C "$P" rm -qf b.py

# --- tarama
run "$K/bin/opengrep$EXE" test --config "$K/rules" "$K/tests/rules"; check "kod kurallari" 0 $rc
want="$(grep -rho 'ruleid:' "$K/tests/rules" | wc -l | tr -d ' ')"
got="$("$K/bin/opengrep$EXE" scan --quiet --json --config "$K/rules" "$ROOT/tests/rules" | grep -o '"check_id"' | wc -l | tr -d ' ')"
check "kurallar $want hatanin hepsini buluyor" "$want" "$got"
mkdir "$T/gecici"; TMPDIR="$T/gecici" run "$K/oneshot" scan "$P"; check "temiz proje 0 doner" 0 $rc
check "tarama gecici dosya birakmaz" "" "$(ls -A "$T/gecici")"
git init -q "$T/kotu"; cp "$ROOT/tests/rules/python.py" "$T/kotu/app.py"
cat > "$T/kotu/package-lock.json" <<'EOF'
{"name":"t","version":"1.0.0","lockfileVersion":3,"packages":{
"":{"name":"t","version":"1.0.0","dependencies":{"flatmap-stream":"0.1.1","lodash":"4.17.15"}},
"node_modules/flatmap-stream":{"version":"0.1.1"},
"node_modules/lodash":{"version":"4.17.15"}}}
EOF
printf 'token = "%s"\n' "$secret" > "$T/kotu/conf.py"
git -C "$T/kotu" add -A; git -C "$T/kotu" commit -qm ilk
rm "$T/kotu/conf.py"; git -C "$T/kotu" add -A; git -C "$T/kotu" commit -qm silindi
run "$K/oneshot" scan "$T/kotu"; check "kotu proje 1 doner" 1 $rc
check "silinen anahtar git gecmisinde bulundu" var "$(has 'BULGU.*Git gecmisinde')"
check "acikli paket bulundu" var "$(has lodash)"
check "zararli paket bulundu" var "$(has flatmap-stream)"
check "kod hatasi bulundu" var "$(has 'BULGU.*Kod hatalari')"
run env ONESHOT_LANG=en "$K/oneshot" scan "$P"; check "Ingilizce cikti" var "$(has 'CLEAN.*Code flaws')"

# --- kayitlar
check "anahtar hicbir kayitta yok" 0 "$(grep -rlF "$secret" "$K/monitor/logs" | wc -l | tr -d ' ')"
run "$K/oneshot" restore 'https://ali:cokgizli@example.com/x' "$T"
check "adresteki parola kayitta gizli" "0 var" "$(grep -rl cokgizli "$K/monitor/logs" | wc -l | tr -d ' ') $(grep -q '\*\*\*@example.com' "$K/monitor/logs/events.jsonl" && echo var)"
if command -v jq >/dev/null 2>&1; then run jq -e .time "$K/monitor/logs/events.jsonl"; check "kayitlar gecerli JSON" 0 $rc; fi
run "$K/oneshot" logs; check "logs ozeti" var "$(has 'scan')"
run "$K/oneshot" logs export "$T/log.tar.gz"; check "logs paketi" "0 var" "$rc $([ -s "$T/log.tar.gz.sha256" ] && echo var)"
touch -t 202001010000 "$K/monitor/logs/scan/2020-01-01T000000Z-1.log"; run "$K/oneshot" verify
check "suresi dolan kayit silinir" yok "$([ -e "$K/monitor/logs/scan/2020-01-01T000000Z-1.log" ] && echo var || echo yok)"

# --- saglamlik
cp "$K/bin/installed" "$T/installed"; cp "$K/tools.lock" "$T/lock"
sed -E 's/[0-9a-f]{8}$/00000000/' "$T/lock" > "$K/tools.lock"
run "$K/install.sh" --yes; check "ozeti tutmayan indirme reddedilir" 2 $rc
check "reddedilince eski kurulum bozulmaz" "$(cat "$T/installed")" "$(cat "$K/bin/installed")"
cp "$T/lock" "$K/tools.lock"
printf 'x' >> "$K/bin/gitleaks$EXE"; run "$K/oneshot" verify; check "degistirilmis arac yakalanir" 1 $rc
run "$K/install.sh" --yes --without opengrep,osv-scanner; check "parca cikarma ve onarma" 0 $rc
run "$K/oneshot" verify; check "kalan araclar saglam" "0 yok" "$rc $(has opengrep)"
run "$K/oneshot" scan "$P"; check "yalniz secilen araclar tarar" "0 yok" "$rc $(has 'Kod hatalari')"

# --- kullanicilara verilen ornek CI dosyasi
copy_kit "$T/ci/.oneshot"; cp -R "$K/bin" "$T/ci/.oneshot/bin"
args="$(sed -n 's#.*run: ./.oneshot/install.sh ##p' "$ROOT/docs/project-ci.yml")"
run "$T/ci/.oneshot/install.sh" $args; check "ornek CI kurulumu" 0 $rc
run "$T/ci/.oneshot/oneshot" scan "$T/ci"; check "ornek CI taramasi" "0 var" "$rc $(has 'Kod hatalari')"

# --- ana sayfa: dil, parca ekle, ayar degistir, kur
run env -u ONESHOT_LANG "$K/install.sh" --setup <<< $'2\nq'; check "ana sayfadan vazgecme" "0 var" "$rc $(has 'nothing was changed')"
mkdir "$T/docker"; printf '#!/bin/sh\nexit 0\n' > "$T/docker/docker"; chmod 755 "$T/docker/docker"
PATH="$T/docker:$PATH" run env -u ONESHOT_LANG "$K/install.sh" --setup <<< $'1\nq'
check "Docker varsa kalkan parcalari listede" "var var var" "$(has 'Kalkan (WAF)') $(has 'Bot Kontrolu') $(has 'Giris Alanlari')"
run env BACKUP_TARGET=8 "$K/oneshot" version; check "yedek hedefi klasor veya adres olmali" 2 $rc
run env -u ONESHOT_LANG "$K/install.sh" --setup <<< $'2\nq'
no() { sed -nE "s/^ +\[.\] +([0-9]+)  $1 .*/\1/p" "$T/out" | head -n 1; } # parcanin ana sayfadaki numarasi
printf '2\n%s\n2\n%s\n1\n%s\n%s\n30\n1\n\n' "$(no Opengrep)" "$(no Restic)" "$T/yedek" "$(no Logs)" > "$T/yanit"
run env -u ONESHOT_LANG "$K/install.sh" --setup < "$T/yanit"; check "ana sayfadan kurulum" 0 $rc
for a in ONESHOT_LANG=en ONESHOT_LOG_DAYS=30 SCAN_LEVEL=error "BACKUP_TARGET=$T/yedek"; do
  check "yanit kaydedildi: ${a%%=*}" 1 "$(grep -cxF "$a" "$K/settings.conf")"; done
run env -u ONESHOT_LANG "$K/oneshot" verify; check "secilen arac geldi" "0 var" "$rc $(has opengrep)"
run env -u ONESHOT_LANG "$K/oneshot" help; check "dil hatirlandi" var "$(has 'Protect')"
printf 'ONESHOT_LOG_DAYS=1;id\n' >> "$K/settings.conf"; run "$K/oneshot" version; check "bozuk ayar calistirilmaz" 0 $rc
run env F2B_MAXRETRY='3;id' "$K/oneshot" version; check "gecersiz ayar reddedilir" 2 $rc

# --- fail2ban ve kalkan ayarlari: yalniz sorular, kurulum yok
sor() { # islev yanitlar degisken
  printf '%b' "$2" | HERE="$K" bash -c 'for f in common log shield setup; do . "$HERE/lib/$f.sh"; done; SETTINGS=/yok; settings_load; ONESHOT_COMPONENTS=shield; '"$1"' >/dev/null; printf "%s" "'"$3"'"'
}
check "fail2ban: 5 yerine 3 deneme" "3 10m 1h 198.51.100.7 yes" "$(sor setup_fail2ban 'h\n3\n\n1h\n198.51.100.7\n\n' '$F2B_MAXRETRY $F2B_FINDTIME $F2B_BANTIME $F2B_ALLOW $F2B_WEB')"
check "gecersiz yanit yeniden sorulur" 4 "$(sor setup_fail2ban 'h\nuc\n0\n4\n\n\n\n\n' '$F2B_MAXRETRY')"
check "kalkan: Enter standart ayari birakir" "http://host.docker.internal:9 On 10 lts 1" "$(sor setup_shield '\nhttp://localhost:9\n\n' '$SHIELD_BACKEND $SHIELD_MODE $SHIELD_LOGIN_RATE $SHIELD_CHANNEL $SHIELD_PARANOIA')"
check "kalkan: hepsi degistirilebilir" "http://app:3000 web DetectionOnly 18099 5 current 2 10.0.0.1" "$(sor setup_shield '2\nweb\nhttp://app:3000\nh\n2\n18099\n5\n2\n2\n10.0.0.1\n' '$SHIELD_BACKEND $SHIELD_NETWORK $SHIELD_MODE $SHIELD_PORT $SHIELD_LOGIN_RATE $SHIELD_CHANNEL $SHIELD_PARANOIA $SHIELD_TRUSTED_PROXY')"

check "bot kontrolu: Enter yerlesik kontrolu secer" "login 60 |" "$(sor setup_bot-check '\n\n' '$CHECK_SCOPE $CHECK_MINUTES $TURNSTILE_SITEKEY|$TURNSTILE_SECRET')"
check "bot kontrolu: Turnstile ve butun sayfalar" "1x00000000000000000000AA 1x0000000000000000000000000000000AA all uye-ol 30 /api/" "$(sor setup_bot-check '2\n1x00000000000000000000AA\n1x0000000000000000000000000000000AA\nh\n2\nuye-ol\n30\n/api/\n' '$TURNSTILE_SITEKEY $TURNSTILE_SECRET $CHECK_SCOPE $SHIELD_LOGIN_PATHS $CHECK_MINUTES $CHECK_SKIP')"
check "gecit uyarisi: sure secilir" 15 "$(sor setup_gateway '3\n' '$GATEWAY_MINUTES')"
check "sunucu: zaman, port ve bolum" "weekly 06:30 25,587 updates" "$(sor 'can_schedule_root() { :; }; setup_server' '3\n6:30\n06:30\n25,99999\n25,587\nupdates\n' '$SERVER_SCHEDULE $SERVER_TIME $SERVER_PORTS $SERVER_SKIP')"
check "sunucu: yetki yoksa zamanlanmaz" "off|" "$(sor 'can_schedule_root() { return 1; }; setup_server' '\n\n' '$SERVER_SCHEDULE|$SERVER_PORTS')"
check "bilgisayar: gecersiz bolum yeniden sorulur" "wifi,lock" "$(sor setup_device 'kamera\nwifi,lock\n' '$DEVICE_SKIP')"
check "baglanti: liste kapatilir, kendi listesi" "no kotu.example,sahte.net" "$(sor setup_link '2\nkotu.example,sahte.net\n' '$LINK_ONLINE $LINK_BLOCK')"
check "eksik anahtar yerlesik kontrole doner" "|" "$(sor setup_bot-check '2\n1x00000000000000000000AA\n\n\n' '$TURNSTILE_SITEKEY|$TURNSTILE_SECRET')"
check "giris alanlari: ters aralik yeniden sorulur" "5-20 any 10-64" "$(sor setup_login-guard 'h\n20-5\n5-20\n2\n10-64\n\n' '$LOGIN_USER_LENGTH $LOGIN_USER_CHARS $LOGIN_PASS_LENGTH')"
run env TURNSTILE_SECRET='gizli;id' "$K/oneshot" version; check "gecersiz anahtar reddedilir, yazilmaz" "2 yok" "$rc $(has 'gizli;id')"
check "ekran yazilari yalniz Ingilizce karakter" "" "$(LC_ALL=C grep -lE "[^ -~$(printf '\t')]" "$ROOT"/install.sh "$ROOT"/oneshot "$ROOT"/lib/* "$ROOT"/help/*)"

# --- belgeler programla ayni mi: ayar, komut veya menu satiri eklenip belgeye yazilmazsa test duser
# shellcheck disable=SC1090
kit() { ( HERE="$ROOT"; export ONESHOT_LANG="$1"; for f in common log shield setup; do . "$ROOT/lib/$f.sh"; done; eval "$2" ); }
eksik="$(for k in $(kit tr 'echo $SETTING_KEYS'); do for f in docs/tr/ayarlar.md docs/en/settings.md; do grep -qF "| \`$k\` |" "$ROOT/$f" || echo "$f:$k"; done
  grep -q "^$k=" "$ROOT/settings.example.conf" || echo "sablon:$k"; done)"
check "her ayar belgelerde ve sablonda" "" "$eksik"
eksik="$(for k in scan web server device link gateway password shield fail2ban backup restore logs setup update autoupdate verify tool skills version help; do for f in docs/tr/kullanim.md docs/en/usage.md; do grep -qE "^\| \`${k}[ \`]" "$ROOT/$f" || echo "$f:$k"; done; done)"
check "her komut belgelerde" "" "$eksik"
eksik="$(for d in tr en; do for c in opengrep gitleaks osv-scanner hook shield bot-check login-guard fail2ban gateway server device link restic autoupdate skills logs; do
  grep -qF "$(kit $d "component_info $c")" "$ROOT/docs/$d/menu.md" || echo "$d:$c"; done; done)"
check "her menu satiri belgelerde" "" "$eksik"
check "yanlis alarm isaretleri yardimda dogru yazili" "2 2" "$(cat "$ROOT"/help/*.txt | grep -c 'gitleaks:allow') $(cat "$ROOT"/help/*.txt | grep -c ' nosemgrep ')"
cp "$ROOT/settings.example.conf" "$T/sablon.conf"
check "sablon standart degerleri verir" "$(kit tr 'SETTINGS=/yok; settings_load; drop_component hook; for k in $SETTING_KEYS; do echo "$k=${!k}"; done')" \
  "$(kit tr "SETTINGS='$T/sablon.conf'; settings_load; drop_component hook; for k in \$SETTING_KEYS; do echo \"\$k=\${!k}\"; done")"

# --- yalniz denetimler: butun parcalar cikarilabilir, secim hatirlanir
copy_kit "$T/bos/.oneshot"
run "$T/bos/.oneshot/install.sh" --yes --without opengrep,gitleaks,osv-scanner,restic; check "parcasiz kurulum" 0 $rc
run "$T/bos/.oneshot/install.sh" --yes; check "parcasiz secim hatirlanir" "0 yok" "$rc $([ -e "$T/bos/.oneshot/bin/installed" ] && echo var || echo yok)"

# --- mevcut kancalar
git init -q "$T/kancali"; printf '#!/bin/sh\n# benim\n' > "$T/kancali/.git/hooks/pre-commit"
run "$K/install.sh" --yes "$T/kancali"; check "mevcut kancaya dokunulmaz" "# benim" "$(tail -n 1 "$T/kancali/.git/hooks/pre-commit")"
git init -q "$T/ortak"; mkdir "$T/ortak-kanca"; git -C "$T/ortak" config core.hooksPath "$T/ortak-kanca"
run "$K/install.sh" --yes --with hook "$T/ortak"; check "ortak kanca klasorune yazilmaz" "" "$(ls -A "$T/ortak-kanca")"

# --- yedek
export RESTIC_PASSWORD="test-$RANDOM$RANDOM"
run "$K/oneshot" backup "" "$T/kancali"; check "kayitli hedefe yedek" 0 $rc
git init -q "$T/veri"; echo merhaba > "$T/veri/a.txt"
run "$K/oneshot" backup "$T/yedek" "$T/veri"; check "yedek alma" 0 $rc
run "$K/oneshot" restore "$T/yedek" "$T/geri"; check "geri yukleme" "0 merhaba" "$rc $(cat "$T/geri/a.txt")"
run "$K/oneshot" restore "$T/yedek" "$T/geri"; check "dolu klasorun uzerine yazmaz" 2 $rc
RESTIC_PASSWORD=yanlis run "$K/oneshot" restore "$T/yedek" "$T/geri2"; check "yanlis parola reddedilir" 2 $rc

# --- site ve parola
run sh -c "printf 'password123\n' | '$K/oneshot' password"; check "sizmis parola yakalanir" 1 $rc
run "$K/oneshot" web http://example.com; check "sifresiz adres reddedilir" 2 $rc
run "$K/oneshot" web https://github.com; check "site denetimi" "var var" "$(has 'OK.*strict-transport') $(has 'OK.*DMARC')"

# --- baglanti sorgusu: sahte liste, disariya istek gitmez. Iki sayfali cevapta aranan ad ikinci sayfadadir.
mkdir "$T/liste"; cat > "$T/liste/curl" <<'EOF'
#!/bin/sh
case "$*" in
  *q=bozuk.example*) exit 22 ;;
  *q=uzun.example*) echo '{"models":[],"page":0,"pageCount":99}' ;;
  *q=sahte.example*page=1*) echo '{"models":[{"url":"cok-sahte.example","type":"domain"}],"page":0,"pageCount":2}' ;;
  *q=sahte.example*page=2*) echo '{"models":[{"url":"sahte.example","type":"domain"}],"page":1,"pageCount":2}' ;;
  *q=ortak.example*) echo '{"models":[{"url":"ortak.example\/kotu","type":"url"}],"page":0,"pageCount":1}' ;;
  *) echo '{"models":[],"page":0,"pageCount":0}' ;;
esac
EOF
chmod 755 "$T/liste/curl"
bag() { PATH="$T/liste:$PATH" run "$K/oneshot" link "$1"; echo "$rc $(has TEHLIKELI) $(has SUPHELI)"; }
check "baglanti: listedeki site" "1 var yok" "$(bag 'https://SAHTE.example/giris?t=ozelanahtar')"
check "baglanti: alt alan adi" "1 var yok" "$(bag 'http://kargo.sahte.example')"
check "baglanti: @ ile gizlenen site" "1 var yok" "$(bag 'https://banka.com@sahte.example/')"
check "baglanti: benzer ad karistirilmaz" "0 yok yok" "$(bag 'https://hte.example')"
check "baglanti: listedeki sayfa" "1 var yok" "$(bag 'https://ortak.example/kotu?x=1')"
check "baglanti: sitenin baska sayfasi" "1 yok var" "$(bag 'https://ortak.example/iyi')"
check "baglanti: baskasinin sayfasi alt alan adini suclamaz" "0 yok yok" "$(bag 'https://alt.ortak.example')"
check "baglanti: ulasilamazsa veya liste yarimsa temiz demez" "2 yok yok 2 yok yok" "$(bag bozuk.example) $(bag uzun.example)"
check "baglanti: kisaltilmis ve gecersiz adres" "2 yok yok 2 yok yok" "$(bag 'https://bit.ly/a') $(bag 'merhaba')"
export LINK_BLOCK=engelli.example
check "baglanti: kendi engel listesi, alt alan adi" "1 var yok 1 var yok 0 yok yok" "$(bag engelli.example) $(bag 'https://a.engelli.example/x') $(bag 'https://benengelli.example')"
check "baglanti: liste kapaliyken temiz demez" "2 yok yok 1 var yok" "$(LINK_ONLINE=no bag sahte.example) $(LINK_ONLINE=no bag engelli.example)"
unset LINK_BLOCK
check "baglanti: ozel anahtar kayda gecmez" 0 "$(grep -c ozelanahtar "$K/monitor/logs/events.jsonl")"

# --- bilgisayar denetimi: sonuc makineye gore degisir, betik hatasi olmamali
run "$K/oneshot" device; check "bilgisayar denetimi calisir" evet "$([ "$rc" -le 2 ] && [ "$(has Yalniz)" = var ] && echo evet)"
DEVICE_SKIP=wifi,disk,lock,startup run "$K/oneshot" device; check "bilgisayar: kapatilan bolume bakilmaz" "var yok" "$(has 'bakilmadi: wifi,disk,lock,startup') $(has 'Disk ')"
if [ "$(uname -s)" != Linux ]; then run "$K/oneshot" device; check "bilgisayar denetimi sonuc verir" "evet var" "$([ "$rc" -le 1 ] && echo evet) $(has 'OK\|EKSIK')"; cat "$T/out"
  run "$K/oneshot" server; check "sunucu denetimi yalniz Linux'ta" 2 $rc; fi

# --- yardim, skill, dogrudan arac
for l in tr en; do for k in $(sed -n 's/^## //p' "$ROOT/help/tr.txt"); do
  ONESHOT_LANG=$l "$K/oneshot" help "$k" >/dev/null 2>&1 || check "yardim $l/$k" 0 1; done; done
for k in scan web server device link gateway password shield login fail2ban backup restore setup logs update autoupdate verify tool skills opengrep gitleaks osv-scanner restic; do
  grep -qx "## $k" "$ROOT/help/tr.txt" || check "yardim konusu $k" var yok; done
run "$K/oneshot" help yok; check "bilinmeyen konu" 2 $rc
run "$K/oneshot" tool gitleaks version; check "arac dogrudan calisir" 0 $rc
run "$K/oneshot" tool sh -c id; check "listede olmayan arac calismaz" 2 $rc
run "$K/oneshot" skills; check "skill kopyalama" 0 $rc
for d in "$ROOT"/skills/*/; do n="$(basename "$d")"; f="$P/.agents/skills/$n/SKILL.md"
  check "skill $n" evet "$(grep -qx "name: $n" "$f" && grep -q '^description: .' "$f" && echo evet)"; done

# --- guncelleme
REPO="$T/yayin"; git init -q "$REPO"; copy_kit "$REPO"; release 90.0.0
G="$T/g/.oneshot"; git clone -q --branch v90.0.0 "$REPO" "$G" 2>/dev/null; cp -R "$K/bin" "$G/bin"
run "$G/oneshot" update --check; check "guncelken 0 doner" 0 $rc
release 90.1.0
run "$G/oneshot" update --check; check "yeni surum haber verilir" "1 90.0.0" "$rc $(cat "$G/VERSION")"
run "$G/oneshot" update < /dev/null; check "onaysiz guncellenmez" 2 $rc
mkdir -p "$G/shield/custom"; echo benim > "$G/shield/custom/nginx.conf"
run "$G/oneshot" update --yes; check "guncelleme, ayar korunur" "0 90.1.0 benim" "$rc $(cat "$G/VERSION") $(cat "$G/shield/custom/nginx.conf")"
sed -E 's/[0-9a-f]{8}$/00000000/' "$ROOT/tools.lock" > "$REPO/tools.lock"; release 90.2.0
run "$G/oneshot" update --yes; check "bozuk surum geri alinir" "2 90.1.0" "$rc $(cat "$G/VERSION")"
run "$G/oneshot" verify; check "geri donuste araclar saglam" 0 $rc
cp "$ROOT/tools.lock" "$REPO/tools.lock"; release 90.3.0; echo '# elle' >> "$G/README.md"
run "$G/oneshot" update --yes; check "elle degisen dosyanin ustune yazmaz" 2 $rc

# --- zamanlanmis guncelleme. Linux ve macOS'ta sahte crontab kullanilir.
mkdir "$T/sahte"; printf '1 1 * * * baska-is\n' > "$T/cron"
printf '#!/bin/sh\nif [ "$1" = -l ]; then cat "%s"; else cat > "%s.yeni"; mv "%s.yeni" "%s"; fi\n' "$T/cron" "$T/cron" "$T/cron" "$T/cron" > "$T/sahte/crontab"
chmod 755 "$T/sahte/crontab"
if [ -z "$EXE" ] || [ -n "${CI:-}" ]; then
  PATH="$T/sahte:$PATH"
  run "$G/oneshot" autoupdate on; run "$G/oneshot" autoupdate on; check "otomatik guncelleme acilir" 0 $rc
  [ -n "$EXE" ] || check "iki kez acmak tek gorev birakir" 1 "$(grep -c 'update --yes' "$T/cron")"
  run "$G/oneshot" autoupdate off; check "kapatilir" var "$(has kapali)"
  check "baska gorevlere dokunmaz" "1 1 * * * baska-is" "$(cat "$T/cron")"
fi

run "$K/install.sh" --uninstall; check "kaldirma" "0 yok yok" "$rc $([ -e "$P/.git/hooks/pre-commit" ] && echo var || echo yok) $([ -e "$K/bin" ] && echo var || echo yok)"
finish
