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

# Kullanicinin kendi dosyalari: guncelleme bunlara dokunmaz.
shield_files() {
  local d="$HERE/shield/custom" f
  mkdir -p "$d" "$LOGS/shield"
  for f in nginx.conf rules-before.conf rules-after.conf; do
    [ -e "$d/$f" ] || printf '# Kendi ayarlariniz / your own settings: docs/tr/kalkan.md - docs/en/shield.md\n' > "$d/$f"
  done
  # Kapsayici baska bir kullaniciyla calisir: ayarlari okur, log klasorune yazar.
  # Ust klasor (monitor/logs) yalniz sahibine acik oldugu icin baskalari giremez.
  chmod 644 "$d"/*.conf "$HERE/shield/limits.conf"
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
  local u n x
  u="$(shield_url)"
  [ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$u/healthz")" = 200 ] || { bad "$(T "kalkan cevap vermiyor" "the shield does not answer"): $u"; return 1; }
  ok "$(T "kalkan calisiyor" "the shield is running"): $u"
  n="$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u/")"
  case "$n" in
    000|502|504) bad "$(T "uygulamaya ulasilamiyor" "your app is not reachable") ($n): ${SHIELD_BACKEND:-?}"
         T "          Uygulama yalniz 127.0.0.1 dinliyor olabilir: oneshot help shield" "          The app may listen on 127.0.0.1 only: oneshot help shield" ;;
    403) bad "$(T "ana sayfa engelleniyor, yanlis alarm olabilir" "the home page is blocked, maybe a false alarm") (403)" ;;
    *) ok "$(T "normal istek geciyor" "normal requests pass") ($n)" ;;
  esac
  x="$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u/?oneshot=%3Cscript%3Ealert(1)%3C/script%3E")"
  if [ "$x" = 403 ]; then ok "$(T "ornek saldiri engellendi" "the sample attack was blocked") (403)"
  elif [ "$SHIELD_MODE" != On ]; then ok "$(T "izleme modu: saldiri yalniz kaydedilir" "watch mode: attacks are only logged") ($x)"
  else bad "$(T "ornek saldiri engellenmedi" "the sample attack was not blocked") ($x)"; return 1; fi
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
  shield_up || die "$(T "kalkan baslamadi" "the shield did not start")"
  say "$(T "Kalkan calisiyor" "The shield is running"): $(shield_url) -> $SHIELD_BACKEND (${SHIELD_CHANNEL}, ${SHIELD_MODE})"
  T "Uygulamanin kendi portunu disariya kapatin; yoksa kalkan atlanabilir." "Close your app's own port to the outside, or the shield can be bypassed."
}
