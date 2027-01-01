# shellcheck shell=bash
# fail2ban: yalniz Debian ve Ubuntu. Paketi dagitimin kendisi verir ve gunceller.
# Ayar kaliplari: monitor/fail2ban/
F2B_ETC=/etc/fail2ban
F2B_FILES="jail.d/oneshot-ssh.local jail.d/oneshot-web.local filter.d/oneshot-web.conf filter.d/sshd.local"

f2b() { as_root fail2ban-client "$@"; }

f2b_remove_files() {
  local f
  for f in $F2B_FILES; do
    if as_root grep -q one-shot-security "$F2B_ETC/$f" 2>/dev/null; then as_root rm -f "$F2B_ETC/$f"; fi
  done
}
f2b_undo() { f2b_remove_files; as_root systemctl restart fail2ban 2>/dev/null || true; }

f2b_write() { # kalip hedef
  sed -e "s|@PORTS@|$ports|" -e "s|@MAXRETRY@|$F2B_MAXRETRY|" -e "s|@FINDTIME@|$F2B_FINDTIME|" \
      -e "s|@BANTIME@|$F2B_BANTIME|" -e "s|@ALLOW@|$allow|" -e "s|@WEBPORT@|$SHIELD_PORT|" -e "s|@LOG@|$LOGS/shield/error.log|" \
      "$HERE/monitor/fail2ban/$1" | as_root tee "$F2B_ETC/$2" >/dev/null || { f2b_undo; die "$F2B_ETC/$2"; }
}

f2b_wait() { # jail
  local i
  for i in 1 1 1 2 2 2 3 3 3 3; do
    f2b status "$1" >/dev/null 2>&1 && return 0
    sleep "$i"
  done
  return 1
}

f2b_on() {
  local allow ports="" ip ssh=0 web=0 f client="${SSH_CONNECTION:-}"
  # SSH ile bagli olan kisi kendini disarida birakmasin.
  for ip in "$@" "${client%% *}"; do
    [ -n "$ip" ] || continue
    valid_ip "$ip" || die "$(T "gecersiz adres" "invalid address"): $ip"
    case " ${F2B_ALLOW//,/ } " in *" $ip "*) ;; *) F2B_ALLOW="${F2B_ALLOW:+$F2B_ALLOW,}$ip" ;; esac
  done
  allow="127.0.0.1/8 ::1${F2B_ALLOW:+ ${F2B_ALLOW//,/ }}"
  fail2ban_possible || die "$(T "fail2ban yalniz systemd kullanan Debian ve Ubuntu'da kurulur" "fail2ban is only set up on Debian and Ubuntu with systemd")"
  if [ -x /usr/sbin/sshd ]; then ssh=1; fi
  if [ "$F2B_WEB" = yes ] && [ -n "$SHIELD_BACKEND" ]; then web=1; fi
  [ "$ssh$web" != 00 ] || die "$(T "korunacak bir sey yok: SSH sunucusu da kalkan da yok" "nothing to protect: no SSH server and no shield")"
  case "$LOGS" in *[!A-Za-z0-9/._-]*) [ "$web" = 0 ] || die "$(T "klasor yolunda bosluk veya ozel karakter olmamali" "the folder path must not contain spaces or special characters"): $LOGS" ;; esac
  for f in $F2B_FILES; do
    if as_root test -e "$F2B_ETC/$f" && ! as_root grep -q one-shot-security "$F2B_ETC/$f"; then
      die "$(T "bu dosya size ait gorunuyor, uzerine yazilmadi" "this file seems to be yours, it was not overwritten"): $F2B_ETC/$f"
    fi
  done
  if [ "$ssh" = 1 ] && ! as_root test -e "$F2B_ETC/jail.d/oneshot-ssh.local" &&
     command -v fail2ban-client >/dev/null 2>&1 && f2b status sshd >/dev/null 2>&1; then
    T "fail2ban zaten SSH'yi koruyor; o ayara dokunulmadi." "fail2ban already protects SSH; that setup was left alone."
    ssh=0
    if [ "$web" = 0 ]; then return 0; fi
  fi
  T "fail2ban kuruluyor (sistem paketi)" "Installing fail2ban (system package)"
  as_root env DEBIAN_FRONTEND=noninteractive apt-get update -qq || die "apt-get update"
  as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq fail2ban python3-systemd nftables >/dev/null || die "apt-get install fail2ban"
  f2b_remove_files
  if [ "$ssh" = 1 ]; then
    as_root mkdir -p /run/sshd
    ports="$(as_root /usr/sbin/sshd -T 2>/dev/null | awk '$1=="port"{print $2}' | paste -sd, -)"
    ports="${ports:-22}"
    f2b_write sshd-filter.conf filter.d/sshd.local
    f2b_write ssh-jail.conf jail.d/oneshot-ssh.local
  fi
  if [ "$web" = 1 ]; then
    shield_files
    f2b_write web-filter.conf filter.d/oneshot-web.conf
    f2b_write web-jail.conf jail.d/oneshot-web.local
  fi
  as_root fail2ban-client -t >/dev/null || { f2b_undo; die "$(T "fail2ban ayari gecersiz, geri alindi" "invalid fail2ban setup, undone")"; }
  as_root systemctl enable fail2ban >/dev/null 2>&1
  as_root systemctl restart fail2ban || { f2b_undo; die "$(T "fail2ban baslamadi, geri alindi" "fail2ban did not start, undone")"; }
  if [ "$ssh" = 1 ]; then f2b_wait sshd || { f2b_undo; die "$(T "SSH korumasi acilmadi, geri alindi" "SSH protection did not start, undone")"; }; fi
  if [ "$web" = 1 ]; then f2b_wait oneshot-web || { f2b_undo; die "$(T "web korumasi acilmadi, geri alindi" "web protection did not start, undone")"; }; fi
  add_component fail2ban; settings_save
  # Yasak kayitlari da ayni klasorden gorulsun. Dosyanin kendisi sisteme aittir.
  mkdir -p "$LOGS/fail2ban"; ln -sfn "$F2B_LOG" "$LOGS/fail2ban/fail2ban.log"
  if [ "$ssh" = 1 ]; then say "$(T "SSH korumasi acik, port" "SSH protection is on, port"): $ports"; fi
  if [ "$web" = 1 ]; then T "Web korumasi acik: kalkana tekrar tekrar takilan adres yasaklanir" "Web protection is on: addresses that keep hitting the shield are banned"; fi
  say "$(T "$F2B_MAXRETRY yanlis deneme / $F2B_FINDTIME -> $F2B_BANTIME yasak" "$F2B_MAXRETRY failed attempts / $F2B_FINDTIME -> banned for $F2B_BANTIME")"
  say "$(T "Yasaklanmayacak adresler" "Never banned"): $allow"
}

# Belgeler icin ayrilmis bir adresi yasaklayip kaldirir; kimseyi etkilemez.
f2b_test() {
  local ip=203.0.113.99 rules j n=0
  for j in sshd oneshot-web; do
    f2b status "$j" >/dev/null 2>&1 || continue
    n=$((n + 1))
    f2b set "$j" banip "$ip" >/dev/null || { bad "$j: $(T "yasaklanamadi" "could not ban")"; continue; }
    sleep 2
    rules="$(as_root nft list ruleset 2>/dev/null; as_root iptables -S 2>/dev/null)"
    f2b set "$j" unbanip "$ip" >/dev/null
    if [[ "$rules" == *"$ip"* ]]; then ok "$j: $(T "yasak guvenlik duvarina isleniyor" "bans reach the firewall")"
    else bad "$j: $(T "yasak guvenlik duvarinda gorunmuyor" "the ban did not reach the firewall")"; fi
  done
  [ "$n" != 0 ] || bad "$(T "koruma kapali" "protection is off")"
  return "$WARN"
}

cmd_fail2ban() {
  local c="${1:-}" j n=0
  [ "$(uname -s)" = Linux ] || die "$(T "fail2ban yalniz Linux sunucular icindir" "fail2ban is only for Linux servers")"
  [ $# -eq 0 ] || shift
  case "$c" in
    on) f2b_on "$@"; return ;;
    off|status|test|unban) ;;
    *) usage fail2ban; exit 2 ;;
  esac
  command -v fail2ban-client >/dev/null 2>&1 || die "$(T "fail2ban kurulu degil. Once" "fail2ban is not installed. First run"): oneshot fail2ban on"
  case "$c" in
    off) f2b_undo; drop_component fail2ban; settings_save
         T "Ayarimiz kaldirildi. Programi silmek icin: sudo apt-get remove fail2ban" "Our setup was removed. To delete the program: sudo apt-get remove fail2ban" ;;
    status) for j in sshd oneshot-web; do f2b status "$j" 2>/dev/null && n=1; done
            [ "$n" = 1 ] || die "$(T "koruma kapali" "protection is off")" ;;
    test) f2b_test || exit 1 ;;
    unban) valid_ip "${1:-}" || die "$(T kullanim usage): oneshot fail2ban unban IP"
           f2b unban "$1" >/dev/null || die "$(T "kaldirilamadi" "could not unban")"
           say "$(T "Yasak kaldirildi" "Unbanned"): $1" ;;
  esac
}
