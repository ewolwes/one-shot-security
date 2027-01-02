# shellcheck shell=bash
# Kayitlar: monitor/logs altinda, yalniz sahibi okuyabilir.

# Adres icindeki kullanici:parola bolumunu gizler, denetim karakterlerini atar.
log_clean() { printf '%s' "$*" | sed -E 's#://[^/@ ]*@#://***@#g' | tr -d '\000-\037' | cut -c1-300; }
json() { log_clean "$*" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

# Her komut icin tek satir JSON: ne zaman, kim, ne, sonuc.
log_event() { # komut cikis saniye dosya argumanlar...
  local c="$1" rc="$2" sec="$3" f="$4" res line
  shift 4
  [ "${ONESHOT_LOG:-1}" != 0 ] || return 0
  case "$rc" in 0) res=ok ;; 1) res=finding ;; *) res=error ;; esac
  line="$(printf '{"time":"%s","host":"%s","user":"%s","version":"%s","command":"%s","args":"%s","result":"%s","exit":%s,"seconds":%s,"log":"%s"}' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(json "$(uname -n)")" "$(json "$(id -un)")" "$(cat "$HERE/VERSION")" \
    "$c" "$(json "$*")" "$res" "$rc" "$sec" "$(json "$f")")"
  mkdir -p "$LOGS"
  printf '%s\n' "$line" >> "$LOGS/events.jsonl"
  if [ "$ONESHOT_SYSLOG" = yes ] && command -v logger >/dev/null 2>&1; then logger -t one-shot-security "$line"; fi
  if [ "$(wc -c < "$LOGS/events.jsonl")" -gt 5000000 ]; then
    mv "$LOGS/events.jsonl" "$LOGS/events-$(date -u +%Y%m%dT%H%M%SZ).jsonl"
  fi
  # Sure siniri. Kalkanin kendi dosyalari boyuta gore doner (shield/compose.yaml).
  find "$LOGS" -type f \( -name '*Z-*.log' -o -name 'events-*.jsonl' \) -mtime "+$ONESHOT_LOG_DAYS" -exec rm -f {} + 2>/dev/null
  return 0
}

run_event() {
  local c="$1" start rc
  shift
  start="$(date +%s)"
  ( "cmd_$c" "$@" ); rc=$?
  # "tool" argumanlarinda gizli bilgi olabilir; yalniz aracin adi yazilir.
  [ "$c" != tool ] || set -- "${1:-}"
  # Baglantida kisiye ozel anahtar olabilir; yalniz site adi yazilir.
  [ "$c" != link ] || set -- "$(link_host "${1:-}")"
  log_event "$c" "$rc" "$(($(date +%s) - start))" "" "$@"
  return "$rc"
}

# Komutu calistirir, ciktisini hem ekrana hem kendi dosyasina yazar.
run_logged() {
  local c="$1" f start rc
  shift
  start="$(date +%s)"
  if [ "${ONESHOT_LOG:-1}" = 0 ]; then ( "cmd_$c" "$@" ); return $?; fi
  mkdir -p "$LOGS/$c"
  f="$c/$(date -u +%Y-%m-%dT%H%M%SZ)-$$.log"
  printf '# oneshot %s %s\n' "$c" "$(log_clean "$*")" > "$LOGS/$f"
  ( "cmd_$c" "$@" ) 2>&1 | tee -a "$LOGS/$f"
  rc="${PIPESTATUS[0]}"
  log_event "$c" "$rc" "$(($(date +%s) - start))" "$f" "$@"
  return "$rc"
}

F2B_LOG=/var/log/fail2ban.log
f2b_log() { if [ -r "$F2B_LOG" ]; then cat "$F2B_LOG"; elif [ -e "$F2B_LOG" ]; then as_root cat "$F2B_LOG"; fi; }
# Donmus dosyalar eskiden yeniye.
shield_log() { local i; for i in 5 4 3 2 1; do cat "$LOGS/shield/$1.$i" 2>/dev/null; done; cat "$LOGS/shield/$1" 2>/dev/null; }

cmd_logs() {
  local what="${1:-}" f
  case "$what" in
    "")
      T "Son islemler" "Recent activity"
      if [ -f "$LOGS/events.jsonl" ]; then
        tail -n 15 "$LOGS/events.jsonl" |
          sed -E 's/.*"time":"([^"]*)".*"command":"([^"]*)","args":"(([^"\\]|\\.)*)","result":"([^"]*)".*/\1\t\5\t\2 \3/' |
          awk -F'\t' '{printf "  %-21s %-8s %s\n", $1, $2, $3}'
      else T "  kayit yok" "  nothing recorded yet"; fi
      say ""
      say "$(T Klasor Folder): $LOGS ($(du -sh "$LOGS" 2>/dev/null | cut -f1))"
      say "$(T "Sure siniri" "Kept for"): $ONESHOT_LOG_DAYS $(T gun days)"
      ;;
    report)
      T "Islemler (sonuca gore)" "Activity (by result)"
      cat "$LOGS"/events*.jsonl 2>/dev/null | sed -E 's/.*"command":"([^"]*)".*"result":"([^"]*)".*/\1 \2/' | sort | uniq -c | sort -rn | head -n 20
      T "Kalkanin engelledigi adresler" "Addresses blocked by the shield"
      shield_log error.log | sed -nE 's/^.*\[error\] [0-9#]+: \*[0-9]+ \[client ([0-9A-Fa-f.:]+)\] ModSecurity: Access denied.*/\1/p' | sort | uniq -c | sort -rn | head -n 10
      T "Hiz sinirina takilan adresler" "Rate-limited addresses"
      shield_log error.log | sed -nE 's/^.*\[error\] [0-9#]+: \*[0-9]+ limiting requests, .* client: ([0-9A-Fa-f.:]+), server.*/\1/p' | sort | uniq -c | sort -rn | head -n 10
      T "Fail2ban yasaklari" "Fail2ban bans"
      f2b_log | sed -nE 's/^.*NOTICE +\[([a-z-]+)\] (Increase )?Ban ([0-9A-Fa-f.:]+).*/\3 (\1)/p' | sort | uniq -c | sort -rn | head -n 10
      ;;
    export)
      f="${2:-}"; [ -n "$f" ] || die "$(T kullanim usage): oneshot logs export FILE.tar.gz"
      [ ! -e "$f" ] || die "$(T "Dosya zaten var" "File already exists"): $f"
      if has_component fail2ban; then f2b_log > "$LOGS/fail2ban/export.log"; fi
      tar -czf "$f" -C "$HERE/monitor" logs || die "$(T "Paketlenemedi" "Could not pack")"
      printf '%s  %s\n' "$(sha256 "$f")" "$(basename "$f")" > "$f.sha256"
      say "$f"; say "$f.sha256"
      ;;
    fail2ban) f2b_log | tail -n "${2:-40}" ;;
    shield) shield_log error.log | tail -n "${2:-20}"; shield_log access.json | tail -n "${2:-20}" ;;
    scan|web|server|device|backup|restore|update|verify|autoupdate)
      f="$(find "$LOGS/$what" -type f -name '*.log' 2>/dev/null | sort | tail -n 1)"
      [ -n "$f" ] || die "$(T "Kayit yok" "No log yet"): $what"
      say "$f"; cat "$f" ;;
    *) usage logs; exit 2 ;;
  esac
}
