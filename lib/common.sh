# shellcheck shell=bash
# Ortak parcalar: dil, ayarlar, yollar. Dogrudan calistirilmaz.
umask 077
BIN="$HERE/bin"
LOGS="$HERE/monitor/logs"
SETTINGS="$HERE/settings.conf"
EXE=""
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) EXE=.exe ;; esac

TOOLS="opengrep gitleaks osv-scanner restic"
SETTING_KEYS="ONESHOT_LANG ONESHOT_COMPONENTS ONESHOT_LOG_DAYS ONESHOT_SYSLOG SCAN_LEVEL BACKUP_TARGET"
SETTING_KEYS="$SETTING_KEYS SHIELD_BACKEND SHIELD_NETWORK SHIELD_CHANNEL SHIELD_MODE SHIELD_BIND SHIELD_PORT SHIELD_PARANOIA"
SETTING_KEYS="$SETTING_KEYS SHIELD_LOGIN_RATE SHIELD_TRUSTED_PROXY SHIELD_REAL_IP_HEADER"
SETTING_KEYS="$SETTING_KEYS F2B_MAXRETRY F2B_FINDTIME F2B_BANTIME F2B_ALLOW F2B_WEB"
SETTING_KEYS="$SETTING_KEYS SHIELD_LOGIN_PATHS CHECK_SCOPE CHECK_MINUTES CHECK_SKIP TURNSTILE_SITEKEY TURNSTILE_SECRET"
SETTING_KEYS="$SETTING_KEYS LOGIN_USER_LENGTH LOGIN_USER_CHARS LOGIN_PASS_LENGTH"
SETTING_KEYS="$SETTING_KEYS SERVER_SCHEDULE SERVER_TIME SERVER_PORTS SERVER_SKIP GATEWAY_MINUTES DEVICE_SKIP LINK_ONLINE LINK_BLOCK"
: "${ONESHOT_LANG:=}"

# Iki dilli metin: T "turkce" "english"
T() { if [ "$ONESHOT_LANG" = tr ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }
die() { printf '%s: %s\n' "$(T HATA ERROR)" "$*" >&2; exit 2; }
say() { printf '%s\n' "$*"; }
ok()  { printf '  [OK]    %s\n' "$1"; }
info() { printf '  [%s]  %s\n' "$(T BILGI NOTE)" "$1"; }
WARN=0
bad() { printf '  [%s] %s\n' "$(T EKSIK MISSING)" "$1"; WARN=1; }

valid_ip() { [[ "$1" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}(/[0-9]{1,2})?$ || "$1" =~ ^[0-9A-Fa-f:]*:[0-9A-Fa-f:]+(/[0-9]{1,3})?$ ]]; }

# Bir ayarin degeri kabul edilebilir mi? Degerler sistem dosyalarina yazildigi icin sikidir.
valid_setting() {
  local v="$2" i
  case "$1" in
    ONESHOT_LANG) [[ "$v" =~ ^(tr|en)$ ]] ;;
    ONESHOT_COMPONENTS) [[ "$v" =~ ^[a-z0-9,-]*$ ]] ;;
    ONESHOT_LOG_DAYS) [[ "$v" =~ ^[1-9][0-9]{0,3}$ ]] ;;
    ONESHOT_SYSLOG|F2B_WEB|LINK_ONLINE) [[ "$v" =~ ^(yes|no)$ ]] ;;
    SHIELD_BACKEND) [[ "$v" =~ ^https?://[][A-Za-z0-9._:-]+(/[A-Za-z0-9._/-]*)?$ ]] ;;
    SHIELD_NETWORK) [[ "$v" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]] ;;
    SCAN_LEVEL) [[ "$v" =~ ^(all|error)$ ]] ;;
    BACKUP_TARGET) [[ "$v" == *[/\\:]* && "$v" != *[[:cntrl:]]* && "$v" != *://*@* ]] ;;
    SHIELD_CHANNEL) [[ "$v" =~ ^(lts|current)$ ]] ;;
    SHIELD_MODE) [[ "$v" =~ ^(On|DetectionOnly)$ ]] ;;
    SHIELD_BIND) valid_ip "$v" ;;
    SHIELD_PORT) [[ "$v" =~ ^[1-9][0-9]{0,4}$ ]] && [ "$v" -le 65535 ] ;;
    SHIELD_PARANOIA) [[ "$v" =~ ^[1-4]$ ]] ;;
    SHIELD_LOGIN_RATE) [[ "$v" =~ ^[1-9][0-9]{0,3}$ ]] ;;
    SHIELD_REAL_IP_HEADER) [[ "$v" =~ ^[A-Za-z][A-Za-z0-9-]*$ ]] ;;
    SHIELD_TRUSTED_PROXY|F2B_ALLOW) for i in ${v//,/ }; do valid_ip "$i" || return 1; done ;;
    SHIELD_LOGIN_PATHS|CHECK_SKIP) [[ "$v" =~ ^[A-Za-z0-9/._-]+(,[A-Za-z0-9/._-]+)*$ ]] ;;
    CHECK_SCOPE) [[ "$v" =~ ^(login|all)$ ]] ;;
    CHECK_MINUTES) [[ "$v" =~ ^[1-9][0-9]{0,3}$ ]] ;;
    TURNSTILE_SITEKEY|TURNSTILE_SECRET) [[ "$v" =~ ^[A-Za-z0-9_-]{20,100}$ ]] ;;
    LOGIN_USER_LENGTH|LOGIN_PASS_LENGTH) [[ "$v" =~ ^([1-9][0-9]{0,2})-([1-9][0-9]{0,2})$ ]] && [ "${BASH_REMATCH[1]}" -le "${BASH_REMATCH[2]}" ] ;;
    LOGIN_USER_CHARS) [[ "$v" =~ ^(ascii|any)$ ]] ;;
    F2B_MAXRETRY) [[ "$v" =~ ^[1-9][0-9]?$ ]] ;;
    F2B_FINDTIME|F2B_BANTIME) [[ "$v" =~ ^[1-9][0-9]{0,5}[smhdw]$ ]] ;;
    SERVER_SCHEDULE) [[ "$v" =~ ^(off|daily|weekly)$ ]] ;;
    SERVER_TIME) [[ "$v" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]] ;;
    SERVER_PORTS) [[ "$v" =~ ^[1-9][0-9]{0,4}(,[1-9][0-9]{0,4})*$ ]] || return 1; for i in ${v//,/ }; do [ "$i" -le 65535 ] || return 1; done ;;
    SERVER_SKIP) [[ "$v" =~ ^(ssh|network|updates|system)(,(ssh|network|updates|system))*$ ]] ;;
    GATEWAY_MINUTES) [[ "$v" =~ ^(1|2|5|10|15|30)$ ]] ;;
    DEVICE_SKIP) [[ "$v" =~ ^(wifi|disk|lock|startup)(,(wifi|disk|lock|startup))*$ ]] ;;
    LINK_BLOCK) [[ "$v" =~ ^[a-z0-9-]+(\.[a-z0-9-]+)+(,[a-z0-9-]+(\.[a-z0-9-]+)+)*$ ]] ;;
    *) return 1 ;;
  esac
}

# Kayitli ayarlari okur; ortam degiskeni ustundur. Dosya calistirilmaz, yalniz okunur.
settings_load() {
  local k v
  if [ -f "$SETTINGS" ]; then
    while IFS='=' read -r k v; do
      v="${v%$'\r'}"
      case " $SETTING_KEYS " in
        *" $k "*) if [ -z "${!k:-}" ] && valid_setting "$k" "$v"; then printf -v "$k" '%s' "$v"; fi ;;
      esac
    done < "$SETTINGS"
  fi
  if [ -z "${ONESHOT_LANG:-}" ]; then
    case "${LC_ALL:-${LANG:-}}" in tr*|TR*) ONESHOT_LANG="tr" ;; *) ONESHOT_LANG="en" ;; esac
  fi
  : "${ONESHOT_LOG_DAYS:=90}" "${ONESHOT_SYSLOG:=no}"
  : "${SCAN_LEVEL:=all}" "${BACKUP_TARGET:=}" "${SHIELD_NETWORK:=}"
  : "${SHIELD_BACKEND:=}" "${SHIELD_CHANNEL:=lts}" "${SHIELD_MODE:=On}" "${SHIELD_BIND:=127.0.0.1}" "${SHIELD_PORT:=8080}"
  : "${SHIELD_PARANOIA:=1}" "${SHIELD_LOGIN_RATE:=10}" "${SHIELD_TRUSTED_PROXY:=127.0.0.1}" "${SHIELD_REAL_IP_HEADER:=X-Real-IP}"
  : "${F2B_MAXRETRY:=5}" "${F2B_FINDTIME:=10m}" "${F2B_BANTIME:=10m}" "${F2B_ALLOW:=}" "${F2B_WEB:=no}"
  : "${SHIELD_LOGIN_PATHS:=login,signin,sign-in,logon,signup,register,giris}"
  : "${CHECK_SCOPE:=login}" "${CHECK_MINUTES:=60}" "${CHECK_SKIP:=}" "${TURNSTILE_SITEKEY:=}" "${TURNSTILE_SECRET:=}"
  : "${LOGIN_USER_LENGTH:=3-64}" "${LOGIN_USER_CHARS:=ascii}" "${LOGIN_PASS_LENGTH:=8-128}"
  : "${SERVER_SCHEDULE:=off}" "${SERVER_TIME:=07:00}" "${SERVER_PORTS:=}" "${SERVER_SKIP:=}"
  : "${GATEWAY_MINUTES:=5}" "${DEVICE_SKIP:=}" "${LINK_ONLINE:=yes}" "${LINK_BLOCK:=}"
  # Kurulumdan once bilesen listesi yoktur: dort arac secili sayilir.
  # "none": kullanici butun parcalari cikarmis, yalniz denetimleri kullaniyor.
  : "${ONESHOT_COMPONENTS:=${TOOLS// /,}}"
  [ "$ONESHOT_COMPONENTS" != none ] || ONESHOT_COMPONENTS=""
  settings_check
}

settings_check() {
  local k
  for k in $SETTING_KEYS; do
    [ -z "${!k}" ] || valid_setting "$k" "${!k}" || die "$(T "Gecersiz ayar" "Invalid setting"): $k$(case "$k" in (*SECRET) ;; (*) echo "=${!k}" ;; esac)"
  done
}

settings_save() {
  local k
  settings_check
  {
    echo "# One Shot Security. Degistirmek icin / to change: oneshot setup"
    [ -n "$ONESHOT_COMPONENTS" ] || echo ONESHOT_COMPONENTS=none
    for k in $SETTING_KEYS; do [ -z "${!k}" ] || printf '%s=%s\n' "$k" "${!k}"; done
  } > "$SETTINGS.new"
  mv "$SETTINGS.new" "$SETTINGS"
}

has_component() { case ",$ONESHOT_COMPONENTS," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
add_component() { has_component "$1" || ONESHOT_COMPONENTS="${ONESHOT_COMPONENTS:+$ONESHOT_COMPONENTS,}$1"; }
drop_component() {
  local c out=""
  for c in ${ONESHOT_COMPONENTS//,/ }; do [ "$c" = "$1" ] || out="${out:+$out,}$c"; done
  ONESHOT_COMPONENTS="$out"
}

tool() {
  [ -x "$BIN/$1$EXE" ] || die "$1 $(T "kurulu degil. Once" "is not installed. First run"): $HERE/install.sh"
  printf '%s\n' "$BIN/$1$EXE"
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1" | cut -d' ' -f1
  else shasum -a 256 < "$1" | cut -d' ' -f1; fi
}

# Kurulum sirasinda ekranda animasyon varken parola sorulmaz (sudo -n).
as_root() {
  if [ "$(id -u)" = 0 ]; then "$@"
  elif [ -n "${ONESHOT_QUIET_SUDO:-}" ]; then sudo -n "$@"
  else sudo "$@"; fi
}

# Kullanicinin crontab'inda bu pakete ait tek satiri yazar veya siler (bos satir: sil).
cron_set() { # kimlik satir
  command -v crontab >/dev/null 2>&1 || die "$(T "Crontab yok. Kendi zamanlayiciniza ekleyin" "No crontab. Add this to your scheduler"): $2"
  case "$HERE" in *[\'%]*) die "$(T "Klasor yolunda ' veya % olmamali" "The folder path must not contain ' or %")" ;; esac
  { crontab -l 2>/dev/null | grep -vF "# $1"; [ -z "$2" ] || printf '%s # %s\n' "$2" "$1"; } | crontab - || die crontab
}

server_plan() { # insanin okuyacagi zamanlama
  case "$SERVER_SCHEDULE" in
    daily) T "Her gun $SERVER_TIME" "Daily $SERVER_TIME" ;;
    weekly) T "Pazartesi $SERVER_TIME" "Mondays $SERVER_TIME" ;;
    *) T "Elle calisir" "Runs by hand" ;;
  esac
}

# Zamanlanmis denetim parola soramaz: root veya parolasiz sudo gerekir (-k: hatirlanan parola sayilmaz).
can_schedule_root() { command -v crontab >/dev/null 2>&1 && { [ "$(id -u)" = 0 ] || sudo -k -n true 2>/dev/null; }; }
in_list() { case ",$2," in *",$1,"*) return 0 ;; *) return 1 ;; esac; } # oge liste

fail2ban_possible() {
  command -v apt-get >/dev/null 2>&1 && [ -d /run/systemd/system ] && { [ "$(id -u)" = 0 ] || command -v sudo >/dev/null 2>&1; }
}
