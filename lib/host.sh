# shellcheck shell=bash
# shellcheck disable=SC2016 # awk ve PowerShell degiskenleri bash'te acilmaz
# Sunucu (VPS) denetimi, ag gecidi uyarisi, yonetici bilgisayari denetimi.
# server ve device yalniz okur, hicbir ayari degistirmez.
PATH="$PATH:/usr/sbin:/sbin"

# --- server
firewall_on() {
  [[ "$(as_root env LC_ALL=C ufw status 2>/dev/null)" != *"Status: active"* ]] || return 0
  ! systemctl is-active -q firewalld 2>/dev/null || return 0
  as_root nft list ruleset 2>/dev/null | awk '
    /hook input/ {on=1; if (/policy drop/) f=1}
    on && /^[ \t]*(drop|reject)[ \t]*$/ {f=1}
    /^[ \t]*}/ {on=0}
    END {exit !f}' && return 0
  as_root iptables -S INPUT 2>/dev/null | grep -qE '^-P INPUT DROP|^-A INPUT -j (DROP|REJECT)'
}

server_ssh() {
  local conf="$SSH_CONF"
  say "== SSH"
  if [ ! -x /usr/sbin/sshd ]; then info "$(T "SSH sunucusu yok" "No SSH server")"; return; fi
  [ -n "$conf" ] || { bad "$(T "SSH ayari okunamadi" "The SSH settings could not be read")"; return; }
  if grep -qE '^(passwordauthentication|kbdinteractiveauthentication) yes' <<< "$conf"; then
    bad "$(T "Parolayla giris acik. Once anahtarla girisi deneyin, sonra: PasswordAuthentication no, KbdInteractiveAuthentication no" "Password login is on. Test key login first, then set: PasswordAuthentication no, KbdInteractiveAuthentication no")"
  else ok "$(T "Yalniz anahtarla giris" "Key login only")"; fi
  if grep -q '^permitrootlogin yes' <<< "$conf"; then bad "$(T "Root parolayla girebilir: PermitRootLogin prohibit-password" "Root may use a password: PermitRootLogin prohibit-password")"
  else ok "$(T "Root parolayla giremez" "Root cannot log in with a password")"; fi
}

server_network() {
  local addr proc port ip ports open=0 ssh_ports allowed=""
  ssh_ports="$(awk '$1=="port"{print $2}' <<< "$SSH_CONF" | paste -sd' ' -)"
  [ -z "$SERVER_PORTS" ] || allowed=" ($(T "izin verdikleriniz" "allowed by you"): $SERVER_PORTS)"
  say "== $(T "Ag" "Network")"
  if firewall_on; then ok "$(T "Guvenlik duvari gelen baglantilari sinirliyor" "The firewall limits incoming connections")"
  else bad "$(T "Sunucuda guvenlik duvari yok. Saglayicinizin panelinde varsa orayi kontrol edin" "No firewall on the server. If your provider has one, check its panel")"; fi
  ports="$(as_root ss -H -tlnp 2>/dev/null)" || open="?"
  while read -r addr proc; do
    [ -n "$addr" ] || continue
    port="${addr##*:}"; ip="${addr%:*}"; ip="${ip%%%*}"; ip="${ip#[}"; ip="${ip%]}"
    case "$ip" in 127.*|::1|::ffff:127.*|10.*|192.168.*|169.254.*|fe80:*|fd*) continue ;; esac
    [[ ! "$ip" =~ ^(172\.(1[6-9]|2[0-9]|3[01])|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7]))\. ]] || continue
    case " 80 443 $ssh_ports ${SERVER_PORTS//,/ } " in *" $port "*) continue ;; esac
    open=1
    bad "$(T "Disariya acik port" "Port open to the outside"): $port $(sed -nE 's/.*\(\("([^"]+)".*/(\1)/p' <<< "$proc")"
  done <<< "$(awk '{print $4, $6}' <<< "$ports" | sort -u)"
  case "$open" in
    0) ok "$(T "Disariya yalniz web ve SSH portlari acik" "Only web and SSH ports are open to the outside")$allowed" ;;
    \?) bad "$(T "Acik portlar okunamadi" "The open ports could not be read") (ss)" ;;
  esac
  if systemctl is-active -q fail2ban 2>/dev/null || systemctl is-active -q crowdsec 2>/dev/null; then ok "$(T "Saldiran adresler yasaklaniyor" "Attacking addresses are banned")"
  else bad "$(T "Saldiran adresi yasaklayan program yok" "Nothing bans attacking addresses"): oneshot fail2ban on"; fi
  if has_component gateway; then ok "$(T "Ag gecidi izleniyor" "The gateway is watched")"
    if [ -s "$LOGS/gateway/changes.log" ]; then info "$(T "Son gecit degisikligi" "Last gateway change"): $(tail -n 1 "$LOGS/gateway/changes.log")"; fi
  else info "$(T "Ag gecidi izlenmiyor" "The gateway is not watched"): oneshot gateway on"; fi
}

server_updates() {
  say "== $(T "Guncelleme" "Updates")"
  if command -v apt-config >/dev/null 2>&1; then
    if command -v unattended-upgrade >/dev/null 2>&1 && apt-config dump APT::Periodic::Unattended-Upgrade | grep -q '"[1-9]'; then
      ok "$(T "Guvenlik guncellemeleri otomatik" "Security updates are automatic")"
    else bad "$(T "Guvenlik guncellemeleri otomatik degil" "Security updates are not automatic"): apt install unattended-upgrades && dpkg-reconfigure unattended-upgrades"; fi
  elif systemctl list-timers 2>/dev/null | grep -qE 'dnf-automatic|dnf5-automatic'; then ok "$(T "Guvenlik guncellemeleri otomatik" "Security updates are automatic")"
  else info "$(T "Otomatik guncelleme bu dagitimda denetlenemedi" "Automatic updates could not be checked on this distribution")"; fi
  [ ! -e /run/reboot-required ] || bad "$(T "Guncellemenin tamamlanmasi icin yeniden baslatma bekliyor" "A reboot is needed to finish an update")"
}

# Sunucuda parola calan yazilim cogu zaman sshd veya PAM dosyalarini degistirir.
server_system() {
  local changed="" p user home n
  say "== $(T "Parola calan degisiklikler ve hesaplar" "Password stealers and accounts")"
  if command -v dpkg >/dev/null 2>&1; then
    for p in $(dpkg-query -W -f '${db:Status-Abbrev} ${Package}\n' 'openssh-*' 'libpam*' sudo login passwd bash 2>/dev/null | awk '$1=="ii"{print $2}'); do
      changed="$changed$(as_root dpkg -V "$p" 2>/dev/null | awk '$2!="c" && $NF !~ "^/usr/share/" {print " " $NF}' | tr -d '\n')"
    done
  elif command -v rpm >/dev/null 2>&1; then
    changed="$(as_root rpm -V openssh-server openssh-clients pam sudo shadow-utils bash 2>/dev/null | awk '$2!="c" && $1 ~ /5/ {print " " $NF}' | tr -d '\n')"
  else info "$(T "Sistem dosyalari bu dagitimda denetlenemedi" "System files could not be checked on this distribution")"; changed="?"; fi
  case "$changed" in "") ok "$(T "SSH, PAM ve sudo dosyalari paketteki haliyle ayni" "SSH, PAM and sudo files match their packages")" ;; \?) ;;
    *) bad "$(T "Paketteki halinden farkli sistem dosyasi" "System file differs from its package"):$changed" ;; esac
  if as_root test -s /etc/ld.so.preload; then bad "/etc/ld.so.preload: $(T "her programa kod ekliyor, siz koymadiysaniz inceleyin" "adds code to every program; investigate if you did not set it")"
  else ok "$(T "Programlara gizlice eklenen kod yok" "No code is injected into programs") (ld.so.preload)"; fi
  p="$(as_root grep -rlE '^[^#]*pam_(exec|script)' /etc/pam.d 2>/dev/null | paste -sd' ' -)"
  if [ -n "$p" ]; then bad "$(T "Giris sirasinda program calistiran PAM ayari" "PAM setting that runs a program at login"): $p"; fi
  p="$(awk -F: '$3==0 && $1!="root"{print $1}' /etc/passwd | paste -sd' ' -)"
  if [ -n "$p" ]; then bad "$(T "Root yetkili baska hesap" "Another account with root rights"): $p"; else ok "$(T "Root yetkili baska hesap yok" "No other account has root rights")"; fi
  p="$(as_root awk -F: '$2==""{print $1}' /etc/shadow 2>/dev/null | paste -sd' ' -)"
  if [ -n "$p" ]; then bad "$(T "Parolasi bos hesap" "Account with an empty password"): $p"; fi
  while IFS=: read -r user _ _ _ _ home _; do
    n="$(as_root awk 'NF && $1 !~ /^#/ {print (NF>2 ? $NF : "?")}' "$home/.ssh/authorized_keys" 2>/dev/null | paste -sd' ' -)"
    [ -z "$n" ] || info "$(T "SSH anahtari olan hesap" "Account with SSH keys"): $user ($(log_clean "$n"))"
  done < /etc/passwd
  p="$(as_root find /etc/cron* /var/spool/cron /etc/systemd/system -type f -mtime -7 2>/dev/null | head -n 8 | paste -sd' ' -)"
  [ -z "$p" ] || info "$(T "Son 7 gunde degisen otomatik gorevler, taniyor musunuz" "Automatic tasks changed in the last 7 days, do you recognise them"): $p"
}

server_check() {
  local part
  [ "$(id -u)" = 0 ] || command -v sudo >/dev/null 2>&1 || die "$(T "Yonetici olarak calistirin" "Run it as root")"
  T "Yalniz okur, hicbir ayari degistirmez." "Read only, no setting is changed."
  SSH_CONF=""
  [ ! -x /usr/sbin/sshd ] || SSH_CONF="$(as_root /usr/sbin/sshd -T 2>/dev/null)"
  for part in ssh network updates system; do
    if in_list "$part" "$SERVER_SKIP"; then info "$(T "Ayarla kapatildi, bakilmadi" "Turned off in the settings, not checked"): $part"
    else "server_$part"; fi
  done
  return "$WARN"
}

cmd_server() {
  local id="one-shot-server $HERE" day="*" f
  [ "$(uname -s)" = Linux ] || die "$(T "Bu denetim Linux sunucular icindir. Bu bilgisayar icin: oneshot device" "This check is for Linux servers. For this computer: oneshot device")"
  case "${1:-}" in
    "") server_check; return ;;
    on)
      can_schedule_root || die "$(T "Zamanli denetim parola soramaz: crontab ve root (veya parolasiz sudo) gerekir. Elle: oneshot server" "A scheduled check cannot ask for a password: it needs crontab and root (or sudo without a password). By hand: oneshot server")"
      [ "$SERVER_SCHEDULE" != off ] || SERVER_SCHEDULE=daily
      [ "$SERVER_SCHEDULE" = daily ] || day=1
      cron_set "$id" "$((10#${SERVER_TIME#*:})) $((10#${SERVER_TIME%:*})) * * $day '$HERE/oneshot' server >/dev/null 2>&1"
      settings_save ;;
    off) cron_set "$id" ""; SERVER_SCHEDULE=off; settings_save ;;
    status) ;;
    *) usage server; exit 2 ;;
  esac
  say "$(T "Sunucu denetimi" "Server check"): $(if [[ "$(crontab -l 2>/dev/null)" == *"# $id"* ]]; then server_plan; else T "Elle calisir" "Runs by hand"; fi)"
  f="$(find "$LOGS/server" -type f -name '*.log' 2>/dev/null | sort | tail -n 1)"
  [ -z "$f" ] || say "$(T "Son denetim" "Last check"): $(basename "$f" | cut -c1-10), $(T "eksik" "missing"): $(grep -cE '^  \[(EKSIK|MISSING)\]' "$f") (oneshot logs server)"
}

# --- gateway: ag gecidinin donanim adresi (MAC) degisirse haber verir
gateway_now() {
  local gw dev
  read -r gw dev <<< "$(ip -4 route show default 2>/dev/null | awk '{for(i=1;i<NF;i++){if($i=="via")g=$(i+1); if($i=="dev")d=$(i+1)}} g{print g, d; exit}')"
  [ -n "$gw" ] || return 1
  # Kucuk bir paket, sistemin gecidin adresini yeniden sormasini saglar.
  ( echo > "/dev/udp/$gw/9" ) 2>/dev/null; sleep 1
  ip -4 neigh show "$gw" dev "$dev" 2>/dev/null | awk -v g="$gw" '{for(i=1;i<NF;i++) if($i=="lladdr"){print g, $(i+1); exit}}'
}

gateway_check() {
  local now old line
  now="$(gateway_now)"; old="$(cat "$LOGS/gateway/state" 2>/dev/null)"
  [ -n "$now" ] || return 0
  mkdir -p "$LOGS/gateway"
  [ "$now" = "$old" ] || printf '%s\n' "$now" > "$LOGS/gateway/state"
  # Gecidin IP'si de degistiyse makine baska aga tasinmistir.
  if [ -z "$old" ] || [ "$now" = "$old" ] || [ "${now%% *}" != "${old%% *}" ]; then return 0; fi
  line="$(date -u +%Y-%m-%dT%H:%M:%SZ) ${now%% *}: ${old#* } -> ${now#* }"
  printf '%s\n' "$line" >> "$LOGS/gateway/changes.log"
  log_event gateway 1 0 gateway/changes.log "$line"
  command -v logger >/dev/null 2>&1 && logger -p auth.warning -t one-shot-security "gateway MAC changed: $line"
  say "$(T "UYARI: ag gecidinin donanim adresi degisti" "WARNING: the hardware address of the gateway changed"): $line"
  T "Saglayici bakim yapmis olabilir. Yapmadiysa ARP Spoofing olabilir, saglayiciya sorun." "Your provider may have done maintenance. If not, it may be ARP spoofing; ask them."
  return 1
}

cmd_gateway() {
  local id="one-shot-gateway $HERE"
  command -v ip >/dev/null 2>&1 || die "$(T "Bu izleme yalniz Linux icindir" "This watch is for Linux only")"
  case "${1:-}" in
    check) gateway_check; return ;;
    on)
      [ -n "$(gateway_now)" ] || die "$(T "Bu sunucuda gecidin donanim adresi gorunmuyor, izleme gerekmez" "This server does not see a hardware address for its gateway, no watch is needed")"
      cron_set "$id" "*/$GATEWAY_MINUTES * * * * '$HERE/oneshot' gateway check >/dev/null"
      gateway_check; add_component gateway; settings_save ;;
    off) cron_set "$id" ""; drop_component gateway; settings_save ;;
    status) ;;
    *) usage gateway; exit 2 ;;
  esac
  if [[ "$(crontab -l 2>/dev/null)" == *"# $id"* ]]; then
    say "$(T "Ag gecidi izleniyor, $GATEWAY_MINUTES dakikada bir" "The gateway is watched, minutes between checks: $GATEWAY_MINUTES"): $(cat "$LOGS/gateway/state" 2>/dev/null)"
    if [ -s "$LOGS/gateway/changes.log" ]; then tail -n 5 "$LOGS/gateway/changes.log"; else T "  Degisiklik yok" "  No changes"; fi
  else T "Ag gecidi izlenmiyor" "The gateway is not watched"; fi
}

# --- device: sunucuya baglanilan bilgisayar
wanted() { ! in_list "$1" "$DEVICE_SKIP"; }
open_wifi() { # ad : kendiliginden baglanan sifresiz ag
  bad "$(T "Sifresiz aga kendiliginden baglaniyor, sahte ag ayni adi kullanabilir. Silin" "Connects to an open network by itself; a fake one can use the same name. Remove it"): $1"
}
startup() { # liste
  wanted startup || return 0
  [ -z "$1" ] || { info "$(T "Kendiliginden baslayan programlar, taniyor musunuz" "Programs that start by themselves, do you recognise them")"; printf '%s\n' "$1" | head -n 25 | sed 's/^/            /'; }
}

device_linux() {
  local id type key auto wifi=0
  if wanted wifi; then
    while IFS=: read -r id type; do
      [ "$type" = 802-11-wireless ] || continue
      key="$(nmcli -g 802-11-wireless-security.key-mgmt connection show "$id" 2>/dev/null)"
      auto="$(nmcli -g connection.autoconnect connection show "$id" 2>/dev/null)"
      if [ -z "$key" ] && [ "$auto" = yes ]; then wifi=1; open_wifi "$(nmcli -g connection.id connection show "$id")"; fi
    done <<< "$(nmcli -t -f UUID,TYPE connection show 2>/dev/null)"
    [ "$wifi" = 1 ] || ! command -v nmcli >/dev/null 2>&1 || ok "$(T "Sifresiz aga kendiliginden baglanmiyor" "Does not join open networks by itself")"
  fi
  if ! wanted disk; then :; elif lsblk -no TYPE 2>/dev/null | grep -q crypt; then ok "$(T "Sifreli disk var" "There is an encrypted disk")"; else bad "$(T "Disk sifreli degil" "The disk is not encrypted") (LUKS)"; fi
  ! wanted lock || case "$(gsettings get org.gnome.desktop.screensaver lock-enabled 2>/dev/null)" in
    true) ok "$(T "Ekran bosta kilitleniyor" "The screen locks when idle")" ;;
    false) bad "$(T "Ekran bosta kilitlenmiyor" "The screen does not lock when idle")" ;;
    *) info "$(T "Ekran kilidi denetlenemedi, ayarlardan bakin" "The screen lock could not be checked, see your settings")" ;;
  esac
  [ ! -s /etc/ld.so.preload ] || bad "/etc/ld.so.preload: $(T "her programa kod ekliyor" "adds code to every program")"
  startup "$(ls "$HOME/.config/autostart" 2>/dev/null)"
}

device_mac() {
  if ! wanted disk; then :; elif [[ "$(fdesetup status 2>/dev/null)" == *"is On"* ]]; then ok "$(T "Disk sifreli" "The disk is encrypted") (FileVault)"; else bad "$(T "Disk sifreli degil" "The disk is not encrypted") (FileVault)"; fi
  ! wanted lock || case "$(sysadminctl -screenLock status 2>&1)" in
    *"is off"*) bad "$(T "Ekran kilidi kapali" "The screen lock is off")" ;;
    *immediate*|*seconds*) ok "$(T "Ekran kilidi acik" "The screen lock is on")" ;;
    *) info "$(T "Ekran kilidi denetlenemedi, ayarlardan bakin" "The screen lock could not be checked, see your settings")" ;;
  esac
  if /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null | grep -qE 'State = [12]'; then ok "$(T "Guvenlik duvari acik" "The firewall is on")"; else bad "$(T "Guvenlik duvari kapali" "The firewall is off")"; fi
  ! wanted wifi || info "$(T "Sifresiz Wi-Fi aglari: Sistem Ayarlari > Wi-Fi > Gelismis listesinden silin" "Open Wi-Fi networks: remove them under System Settings > Wi-Fi > Advanced")"
  startup "$(find "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons -name '*.plist' -exec basename {} .plist \; 2>/dev/null)"
}

device_windows() {
  local dir f wifi=""
  ps() { powershell.exe -NoProfile -NonInteractive -Command "$1" < /dev/null 2>/dev/null | tr -d '\r'; }
  if wanted wifi; then
    # Profil dosyalari dile bagli degildir; Wi-Fi parolalari istenmez.
    dir="$(mktemp -d)"
    MSYS2_ARG_CONV_EXCL='*' netsh wlan export profile "folder=$(cygpath -w "$dir")" >/dev/null 2>&1
    for f in "$dir"/*.xml; do
      [ -f "$f" ] || continue
      wifi="${wifi:-0}"
      if grep -q '<authentication>open</authentication>' "$f" && grep -q '<encryption>none</encryption>' "$f" && grep -q '<connectionMode>auto</connectionMode>' "$f"; then
        wifi=1; open_wifi "$(sed -nE 's#^[[:space:]]*<name>(.*)</name>.*#\1#p' "$f" | head -n 1)"; fi
    done
    rm -rf "$dir"
    case "$wifi" in
      0) ok "$(T "Sifresiz aga kendiliginden baglanmiyor" "Does not join open networks by itself")" ;;
      "") info "$(T "Kayitli Wi-Fi agi bulunamadi, denetlenmedi" "No saved Wi-Fi network was found, nothing was checked")" ;;
    esac
  fi
  ! wanted disk || case "$(ps "(New-Object -ComObject Shell.Application).NameSpace(\$env:SystemDrive).Self.ExtendedProperty('System.Volume.BitLockerProtection')")" in
    1|3|5) ok "$(T "Disk sifreli" "The disk is encrypted") (BitLocker)" ;;
    *) bad "$(T "Disk sifreli gorunmuyor" "The disk does not look encrypted") (BitLocker)" ;;
  esac
  case "$(ps '(Get-MpComputerStatus).RealTimeProtectionEnabled')" in
    True) ok "$(T "Anlik virus korumasi acik" "Real-time virus protection is on") (Defender)" ;;
    *) info "$(T "Defender kapali veya baska bir antivirus var, kontrol edin" "Defender is off or another antivirus is used, please check")" ;;
  esac
  ! wanted lock || info "$(T "Masadan kalkarken ekrani kilitleyin" "Lock the screen when you leave your desk"): Windows + L"
  startup "$(ps 'Get-CimInstance Win32_StartupCommand | ForEach-Object { $_.Name }')"
}

cmd_device() {
  T "Yalniz okur, hicbir ayari degistirmez." "Read only, no setting is changed."
  [ -z "$DEVICE_SKIP" ] || info "$(T "Ayarla kapatildi, bakilmadi" "Turned off in the settings, not checked"): $DEVICE_SKIP"
  case "$(uname -s)" in
    Darwin) device_mac ;;
    Linux)
      if ! command -v nmcli >/dev/null 2>&1 && ! command -v gsettings >/dev/null 2>&1; then
        die "$(T "Bu makine masaustu gibi gorunmuyor. Sunucu icin: oneshot server" "This does not look like a desktop. For a server: oneshot server")"; fi
      device_linux ;;
    *) device_windows ;;
  esac
  return "$WARN"
}
