# shellcheck shell=bash
# WAF kalkani (Docker).

shield_compose() {
  local image files=(-f "$HERE/shield/compose.yaml")
  [ -z "$SHIELD_NETWORK" ] || files+=(-f "$HERE/shield/network.yaml")
  image="$(awk -F'\t' -v c="$SHIELD_CHANNEL" '$1==c{print $2}' "$HERE/shield/images.lock")"
  [ -n "$image" ] || die "shield/images.lock: $SHIELD_CHANNEL"
  BACKEND="${SHIELD_BACKEND:-http://unused}" SHIELD_IMAGE="$image" \
  SHIELD_MODE="$SHIELD_MODE" SHIELD_BIND="$SHIELD_BIND" SHIELD_PORT="$SHIELD_PORT" SHIELD_PARANOIA="$SHIELD_PARANOIA" \
  SHIELD_LOGIN_RATE="$SHIELD_LOGIN_RATE" SHIELD_TRUSTED_PROXY="${SHIELD_TRUSTED_PROXY// /,}" SHIELD_REAL_IP_HEADER="$SHIELD_REAL_IP_HEADER" \
  SHIELD_NETWORK="$SHIELD_NETWORK" docker compose "${files[@]}" "$@"
}

# Virgullu listeyi nginx ve ModSecurity icin "a|b" kalibina cevirir.
as_pattern() { printf '%s' "$1" | sed -e 's/\./\\./g' -e 's/,/|/g'; }

# shellcheck disable=SC2016 # $oss_checked nginx degiskenidir
# Secilen ayarlardan nginx, ModSecurity ve kontrol sayfasi dosyalarini uretir.
shield_generate() {
  local d="$HERE/shield/run" ip login skip gate="" chars range
  mkdir -p "$d"; chmod 700 "$d"
  # Imzalama anahtari bir kez uretilir; degisirse butun ziyaretciler yeniden kontrol edilir.
  [ -s "$d/key" ] || head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$d/key"
  login="$(as_pattern "$SHIELD_LOGIN_PATHS")"; skip="$(as_pattern "$CHECK_SKIP")"

  if has_component bot-check && [ "$SHIELD_MODE" = On ]; then
    if [ "$CHECK_SCOPE" = all ]; then
      gate='    "~^(?!OPTIONS:)" $oss_checked;'
    else
      # Girise gelen sayfa istegi ve her form gonderimi; resim ve betikler serbest.
      gate='    "~^(GET|HEAD):1:.*text/html" $oss_checked;'$'\n''    "~^(POST|PUT|PATCH):1:" $oss_checked;'
    fi
    gate="    \"~^[A-Z]+:[01]:skip\" \"\";"$'\n'"$gate"
  fi
  {
    echo "# Otomatik uretilir, degistirmeyin: oneshot setup"
    for ip in ${SHIELD_TRUSTED_PROXY//,/ }; do echo "set_real_ip_from $ip;"; done
    cat <<EOF
real_ip_header $SHIELD_REAL_IP_HEADER;
real_ip_recursive on;
js_engine qjs;
js_path /etc/nginx/oneshot;
js_import check from check.js;
js_fetch_trusted_certificate /etc/ssl/certs/ca-certificates.crt;
js_fetch_timeout 10s;
js_set \$oss_checked check.gate;
map \$uri \$oss_login {
    default 0;
    "~*($login)" 1;
}
map \$uri \$oss_skip {
    default "";
    "~^(/healthz\$|/robots\.txt|/favicon\.ico|/\.well-known/|/\.oneshot/verify\$${skip:+|$skip})" skip;
}
map "\$request_method:\$oss_login:\$oss_skip:\$http_accept" \$oss_gate {
    default "";
$gate
}
EOF
  } > "$d/site.conf"

  cat > "$d/config.js" <<EOF
export default {
    key: '$(cat "$d/key")', siteKey: '$TURNSTILE_SITEKEY', secret: '$TURNSTILE_SECRET', minutes: $CHECK_MINUTES,
    userLength: '$LOGIN_USER_LENGTH', passLength: '$LOGIN_PASS_LENGTH', userChars: '$LOGIN_USER_CHARS',
};
EOF

  {
    echo "# Otomatik uretilir, degistirmeyin: oneshot setup"
    if has_component login-guard; then
      chars='[A-Za-z0-9._@+-]'
      # Karakter sayilir, bayt degil: cok baytli harfler tek sayilir. Denetim karakterleri hic gecmez.
      range='(?:[\x20-\x7e]|[\xc2-\xf4][\x80-\xbf]{1,3})'
      [ "$LOGIN_USER_CHARS" = ascii ] || chars="$range"
      # Engelleyen kuralin degeri hata kaydina yazilir. Parola sizmasin diye ilk iki kural
      # yalniz isaret koyar, engelleme o isarete bakar.
      cat <<EOF
SecRule REQUEST_METHOD "!@rx ^(?:POST|PUT|PATCH)\$" "id:1000101,phase:2,pass,nolog,skipAfter:END-ONESHOT-LOGIN"
SecRule REQUEST_FILENAME "!@rx (?i)(?:$login)" "id:1000102,phase:2,pass,nolog,t:none,t:urlDecodeUni,skipAfter:END-ONESHOT-LOGIN"
SecRule ARGS:'/(?i)(^|[._\[])(user|username|user_name|userid|login|email|e-mail|mail|kullanici|kullaniciadi|kullanici_adi)\]?\$/' "!@rx ^$chars{${LOGIN_USER_LENGTH/-/,}}\$" "id:1000103,phase:2,pass,nolog,noauditlog,t:none,setvar:tx.oneshot_bad_field=1"
SecRule ARGS:'/(?i)(^|[._\[])(pass|passwd|password|pwd|parola|sifre|new_password|password_confirmation)\]?\$/' "!@rx ^$range{${LOGIN_PASS_LENGTH/-/,}}\$" "id:1000104,phase:2,pass,nolog,noauditlog,t:none,setvar:tx.oneshot_bad_field=1"
SecRule TX:oneshot_bad_field "@eq 1" "id:1000105,phase:2,deny,status:422,log,noauditlog,msg:'Login field length or characters'"
SecMarker END-ONESHOT-LOGIN
EOF
    fi
  } > "$d/login-rules.conf"
}

# Kullanicinin kendi dosyalari: guncelleme bunlara dokunmaz.
shield_files() {
  local d="$HERE/shield/custom" f
  mkdir -p "$d" "$LOGS/shield"
  for f in nginx.conf rules-before.conf rules-after.conf; do
    [ -e "$d/$f" ] || printf '# Kendi ayarlariniz / your own settings: docs/tr/kalkan.md - docs/en/shield.md\n' > "$d/$f"
  done
  shield_generate
  # Kapsayici baska bir kullaniciyla calisir: ayarlari okur, log klasorune yazar.
  # Ust klasor (monitor/logs) yalniz sahibine acik oldugu icin baskalari giremez.
  chmod 644 "$d"/*.conf "$HERE"/shield/limits.conf "$HERE"/shield/check/* "$HERE"/shield/run/*
  chmod 700 "$LOGS"; chmod 777 "$LOGS/shield"
  for f in error.log access.json audit.json; do
    [ -e "$LOGS/shield/$f" ] || { : > "$LOGS/shield/$f"; chmod 666 "$LOGS/shield/$f"; }
  done
}

shield_up() {
  shield_files
  shield_compose up -d --wait --force-recreate --remove-orphans || { shield_compose logs --tail 20; return 1; }
}

shield_url() {
  local h="$SHIELD_BIND"
  [ "$h" != 0.0.0.0 ] || h=127.0.0.1
  printf 'http://%s:%s' "$h" "$SHIELD_PORT"
}

# Kendi kalkanina bir normal, bir zararsiz saldiri istegi gonderir.
shield_test() {
  local u n x page=/ login
  u="$(shield_url)"
  status() { curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$@"; }
  # /robots.txt bot kontrolunden muaftir: butun sayfalar kontrol edilirken de kalkan denenebilir.
  if has_component bot-check && [ "$CHECK_SCOPE" = all ]; then page=/robots.txt; fi
  [ "$(status "$u/healthz")" = 200 ] || { bad "$(T "Kalkan cevap vermiyor" "The shield does not answer"): $u"; return 1; }
  ok "$(T "Kalkan calisiyor" "The shield is running"): $u"
  n="$(status "$u$page")"
  case "$n" in
    000|502|504) bad "$(T "Uygulamaya ulasilamiyor" "Your app is not reachable") ($n): ${SHIELD_BACKEND:-?}"
         T "          Uygulama yalniz 127.0.0.1 dinliyor olabilir: oneshot help shield" "          The app may listen on 127.0.0.1 only: oneshot help shield" ;;
    403) bad "$(T "Ana sayfa engelleniyor, yanlis alarm olabilir" "The home page is blocked, maybe a false alarm") (403)" ;;
    *) ok "$(T "Normal istek geciyor" "Normal requests pass") ($n)" ;;
  esac
  x="$(status "$u$page?oneshot=%3Cscript%3Ealert(1)%3C/script%3E")"
  if [ "$x" = 403 ]; then ok "$(T "Ornek saldiri engellendi" "The sample attack was blocked") (403)"
  elif [ "$SHIELD_MODE" != On ]; then ok "$(T "Izleme modu: saldiri yalniz kaydedilir" "Watch mode: attacks are only logged") ($x)"; return
  else bad "$(T "Ornek saldiri engellenmedi" "The sample attack was not blocked") ($x)"; return 1; fi
  if has_component bot-check; then
    login="${SHIELD_LOGIN_PATHS%%,*}"
    if curl -s -D - -o /dev/null --max-time 20 -H 'Accept: text/html' "$u/${login#/}" | grep -qi '^x-oneshot: check'; then
      ok "$(T "Bot kontrolu giris sayfasinda calisiyor" "The bot check works on the login page")"
    else bad "$(T "Bot kontrolu calismiyor" "The bot check does not work")"; return 1; fi
  fi
}

# Kapsayici icinden "localhost" kalkanin kendisidir; ana makineye cevrilir.
shield_backend() {
  local b
  b="$(printf '%s' "$1" | sed -E 's#^(https?://)(localhost|127\.0\.0\.1)(:|/|$)#\1host.docker.internal\3#')"
  printf '%s' "${b%/}"
}

cmd_shield() {
  command -v docker >/dev/null 2>&1 || die "$(T "Docker gerekli" "Docker is required"): https://docs.docker.com/get-docker/"
  case "${1:-}" in
    stop) shield_compose down --remove-orphans || exit 2
          drop_component shield; settings_save; exit 0 ;;
    status) shield_compose ps; exit ;;
    logs) shield_compose logs --tail "${2:-200}"; exit ;;
    test) shield_test || exit 1; exit "$WARN" ;;
    restart) [ -n "$SHIELD_BACKEND" ] || die "$(T once "first run"): oneshot shield http://localhost:3000" ;;
    http://*|https://*) SHIELD_BACKEND="$(shield_backend "$1")" ;;
    *) usage shield; exit 2 ;;
  esac
  add_component shield; settings_save
  shield_up || die "$(T "Kalkan baslamadi" "The shield did not start")"
  say "$(T "Kalkan calisiyor" "The shield is running"): $(shield_url) -> $SHIELD_BACKEND (${SHIELD_CHANNEL}, ${SHIELD_MODE})"
  T "Uygulamanin kendi portunu disariya kapatin; yoksa kalkan atlanabilir." "Close your app's own port to the outside, or the shield can be bypassed."
}
