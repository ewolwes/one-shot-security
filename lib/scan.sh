# shellcheck shell=bash
# Tarama, site denetimi, parola kontrolu, git kancasi.

gitleaks_config() { if [ -f .gitleaks.toml ]; then echo .gitleaks.toml; else echo "$HERE/rules/gitleaks.toml"; fi; }
scan_files()    { "$BIN/gitleaks$EXE" dir . --config "$(gitleaks_config)" --redact --no-banner --verbose --max-target-megabytes 10; }
scan_history()  { "$BIN/gitleaks$EXE" git . --config "$(gitleaks_config)" --redact --no-banner --verbose; }
# --x-exclude calisilan klasore gore yorumlanir, bu yuzden projenin icinden taranir.
scan_packages() { "$BIN/osv-scanner$EXE" scan source --recursive --x-exclude .oneshot .; }
scan_code() {
  local level=()
  [ "$SCAN_LEVEL" = all ] || level=(--severity ERROR)
  "$BIN/opengrep$EXE" scan --error --quiet --config "$HERE/rules" --exclude .oneshot ${level[@]+"${level[@]}"} .
}

cmd_scan() {
  local dir="${1:-.}" part rc found=0 broken=0 parts="" title summary=""
  [ -d "$dir" ] || die "$(T "klasor yok" "no such folder"): $dir"
  cd "$dir" || exit 2
  if has_component gitleaks; then
    tool gitleaks >/dev/null || exit 2
    parts="files"
    if command -v git >/dev/null 2>&1 && git rev-parse HEAD >/dev/null 2>&1; then parts="$parts history"; fi
  fi
  if has_component osv-scanner; then tool osv-scanner >/dev/null || exit 2; parts="$parts packages"; fi
  if has_component opengrep; then tool opengrep >/dev/null || exit 2; parts="$parts code"; fi
  [ -n "$parts" ] || die "$(T "tarama araci secilmemis" "no scanner selected"): oneshot setup"

  # Cikis tuzagi islev bittikten sonra calisir; degisken bu yuzden yerel degil.
  SCAN_TMP="$(mktemp -d)"; trap 'rm -rf "$SCAN_TMP"' EXIT
  say "$(T Taraniyor Scanning): $PWD"
  for part in $parts; do
    ( "scan_$part" > "$SCAN_TMP/$part" 2>&1; echo $? > "$SCAN_TMP/$part.rc" ) &
  done
  wait

  for part in $parts; do
    case "$part" in
      files) title="$(T "Dosyalarda gizli bilgi" "Secrets in files")" ;;
      history) title="$(T "Git gecmisinde gizli bilgi" "Secrets in git history")" ;;
      packages) title="$(T "Acikli veya zararli paket" "Vulnerable or malicious packages")" ;;
      code) title="$(T "Kod hatalari" "Code flaws")" ;;
    esac
    # Calisma hatasi hicbir zaman "temiz" sayilmaz.
    rc="$(cat "$SCAN_TMP/$part.rc" 2>/dev/null)"
    case "$part:$rc" in
      *:0) rc="$(T TEMIZ CLEAN)" ;;
      *:1) rc="$(T BULGU FOUND)"; found=1 ;;
      packages:128) rc="$(T ATLANDI SKIPPED)" ;;
      *) rc="$(T HATA ERROR)"; broken=1 ;;
    esac
    case "$rc" in TEMIZ|CLEAN|ATLANDI|SKIPPED) ;; *) say ""; say "== $title"; cat "$SCAN_TMP/$part" ;; esac
    summary="$summary$(printf '  %-10s %s' "[$rc]" "$title")"$'\n'
  done
  say ""; T OZET SUMMARY; printf '%s' "$summary"
  [ "$broken" = 0 ] || die "$(T "tarama tam degil, bir arac calismadi" "the scan is incomplete, a tool failed")"
  return "$found"
}

cmd_hook() {
  local g; g="$(tool gitleaks)" || exit 2
  "$g" git --pre-commit --staged --config "$(gitleaks_config)" --redact --no-banner --verbose . || {
    T "Commit durduruldu: gizli bilgi bulundu veya arac calismadi. Anahtari koddan cikarin, iptal edip yenileyin." \
      "Commit stopped: a secret was found or the tool failed. Remove the key from the code, revoke it and create a new one."
    exit 1
  }
}

doh() {
  curl -fsS --max-time 15 -H 'accept: application/dns-json' \
    "https://cloudflare-dns.com/dns-query?name=$1&type=$2${3:-}"
}

# DNS kaydi istenen metni iceriyor mu?
dns_check() { # ad tur aranan tamam eksik [ek]
  local ans
  if ! ans="$(doh "$1" "$2" "${6:-}")"; then bad "$2 $1: $(T "sorgulanamadi" "lookup failed")"
  elif [[ "$ans" == *"$3"* ]]; then ok "$4"
  else bad "$5"; fi
}

cmd_web() {
  local url="${1:-}" domain="${2:-}" host h code c name a
  case "$url" in https://*) ;; *) die "$(T "adres https:// ile baslamali" "the address must start with https://")" ;; esac
  host="${url#https://}"; host="${host%%/*}"; host="${host%%:*}"
  domain="${domain:-${host#www.}}"
  for c in "$host" "$domain"; do
    case "$c" in ''|*[!A-Za-z0-9.-]*) die "$(T "gecersiz adres" "invalid address")" ;; esac
  done

  say "== $url"
  h="$(curl -sS --proto '=https' --max-time 20 -o /dev/null -D - "$url" | tr -d '\r')"
  [ -n "$h" ] || die "$(T "siteye guvenli baglanti kurulamadi" "no secure connection to the site")"
  ok "$(T "TLS sertifikasi gecerli" "TLS certificate is valid")"
  has() { grep -qi "^$1:" <<< "$h"; }
  header() { if has "$1"; then ok "$1"; else bad "$1 ($2)"; fi; }
  header strict-transport-security "$(T "araya girme" "interception")"
  header content-security-policy XSS
  header x-content-type-options XSS
  if has x-frame-options || grep -qi '^content-security-policy:.*frame-ancestors' <<< "$h"; then
    ok "x-frame-options / frame-ancestors"; else bad "x-frame-options / frame-ancestors (clickjacking)"; fi
  while IFS= read -r c; do
    [ -n "$c" ] || continue
    name="${c#*:}"; name="${name# }"; name="${name%%=*}"
    for a in secure httponly samesite; do
      grep -qiE ";[[:space:]]*$a" <<< "$c" || bad "$(T Cerez Cookie) '$name': $a"
    done
  done <<< "$(grep -i '^set-cookie:' <<< "$h")"
  code="$(curl -s --max-time 15 -o /dev/null -w '%{http_code} %{redirect_url}' "http://$host/")"
  case "$code" in
    30?\ https://*|000*) ok "http -> https" ;;
    *) bad "$(T "http, https'e yonlenmiyor" "http does not redirect to https")" ;;
  esac

  say "== DNS: $domain"
  dns_check "$domain" TXT v=spf1 SPF "SPF ($(T "sahte e-posta" "fake mail"))"
  dns_check "_dmarc.$domain" TXT v=DMARC1 DMARC "DMARC ($(T "sahte e-posta" "fake mail"))"
  if grep -qiE 'v=DMARC1[^"]*[; ]p=none' <<< "$(doh "_dmarc.$domain" TXT)"; then bad "DMARC p=none: $(T "yalnizca izliyor" "only watching")"; fi
  dns_check "$domain" A '"AD":true' DNSSEC "DNSSEC ($(T "DNS sahteciligi" "DNS spoofing"))" '&do=1'
  dns_check "$domain" CAA '"Answer"' CAA "CAA ($(T "baskasi sertifika alabilir" "others can get a certificate"))"
  return "$WARN"
}

cmd_password() {
  local p sum list n
  if [ -t 0 ]; then printf '%s: ' "$(T "Parola (gorunmez)" "Password (hidden)")" >&2; IFS= read -rs p; echo >&2; else IFS= read -r p || true; fi
  [ -n "$p" ] || die "$(T "parola bos" "empty password")"
  sum="$(printf '%s' "$p" | if command -v sha1sum >/dev/null 2>&1; then sha1sum; else shasum -a 1; fi)"; p=""
  sum="$(printf '%s' "${sum%% *}" | tr 'a-f' 'A-F')"
  # Yalnizca ozetin ilk 5 karakteri gider (k-anonimlik).
  list="$(curl -fsS --max-time 20 -H 'Add-Padding: true' "https://api.pwnedpasswords.com/range/${sum:0:5}")" ||
    die "$(T "servise ulasilamadi" "service not reachable")"
  n="$(tr -d '\r' <<< "$list" | awk -F: -v s="${sum:5}" '$1==s{print $2}')"
  if [ "${n:-0}" != 0 ]; then say "$(T "SIZMIS: bu parolayi kullanmayin" "LEAKED: do not use this password") ($n)"; return 1; fi
  T "Bilinen sizintilarda yok." "Not found in known leaks."
}
