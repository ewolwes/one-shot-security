# shellcheck shell=bash
# Kurulum ana sayfasi, sorular ve ilerleme animasyonu. Enter her zaman gorunen degeri birakir.

read_line() { IFS= read -r REPLY || die "$(T "Yanit alinamadi, kurulum durdu" "No answer, setup stopped")"; REPLY="${REPLY%$'\r'}"; }

yes_no() { # soru, standart (y|n)
  while :; do
    printf '\n  %s [%s] ' "$1" "$(if [ "$2" = y ]; then T E/h Y/n; else T e/H y/N; fi)"
    read_line
    case "${REPLY:-$2}" in e|E|y|Y) return 0 ;; h|H|n|N) return 1 ;; esac
  done
}

ask() { # AYAR soru aciklama [gizli] : "-" bosaltir
  printf '\n  %s\n  %s\n' "$2" "$3"
  while :; do
    if [ -n "${4:-}" ]; then
      printf '  [%s] > ' "$(if [ -n "${!1}" ]; then T "Kayitli" "Saved"; fi)"
      IFS= read -rs REPLY || die "$1"; REPLY="${REPLY%$'\r'}"; echo
    else printf '  [%s] > ' "${!1}"; read_line; fi
    [ "$REPLY" != - ] || { printf -v "$1" '%s' ""; return; }
    if [ -z "$REPLY" ] || valid_setting "$1" "$REPLY"; then break; fi
    T "  Bu deger uygun degil, tekrar yazin." "  That value is not valid, try again."
  done
  [ -z "$REPLY" ] || printf -v "$1" '%s' "$REPLY"
}

choose() { # AYAR soru deger aciklama [deger aciklama ...]
  local key="$1" i=0 def=1 values=()
  printf '\n  %s\n' "$2"
  shift 2
  while [ $# -gt 1 ]; do
    values+=("$1"); i=$((i + 1))
    [ "$1" != "${!key}" ] || def=$i
    printf '    %s) %s\n' "$i" "$2"
    shift 2
  done
  while :; do
    printf '  [%s] > ' "$def"
    read_line
    if [[ "${REPLY:-$def}" =~ ^[1-9]$ ]] && [ "${REPLY:-$def}" -le "$i" ]; then break; fi
  done
  printf -v "$key" '%s' "${values[${REPLY:-$def} - 1]}"
}

EDIT=0
# Parca yeni ekleniyorsa ayarlar gosterilip sorulur, "Ayarlari Degistir" secildiyse dogrudan sorulara gecilir.
keep_defaults() { [ "$EDIT" = 0 ] && yes_no "$(T "Bu ayarlar uygun mu?" "Are these settings fine?")" y; }
bold() { if can_animate; then printf '\033[1m%s\033[0m\n' "$1"; else printf '%s\n' "$1"; fi; }
title() { echo; bold "  $1"; printf '  %s\n' "${1//?/-}"; }
show() { printf '  %-36s %s\n' "$1" "$2"; }

component_name() {
  case "$1" in
    opengrep) echo "Opengrep" ;; gitleaks) echo "Gitleaks" ;; osv-scanner) echo "OSV-Scanner" ;; restic) echo "Restic" ;;
    hook) echo "Git Hook" ;; shield) T "Kalkan (WAF)" "Shield (WAF)" ;; bot-check) T "Bot Kontrolu" "Bot Check" ;;
    login-guard) T "Giris Alanlari" "Login Fields" ;; fail2ban) echo "Fail2ban" ;;
    gateway) T "Gecit Uyarisi" "Gateway Alert" ;; server) T "Sunucu Denetimi" "Server Check" ;;
    device) T "Bilgisayar" "Computer Check" ;; link) T "Baglanti" "Link Check" ;;
    autoupdate) T "Oto Guncelleme" "Auto Update" ;; skills) echo "AI Skills" ;; logs) T "Kayitlar" "Logs" ;;
  esac
}

component_info() {
  case "$1" in
    opengrep) T "Kod hatalarini arar: SQL Injection, XSS" "Finds code flaws: SQL Injection, XSS" ;;
    gitleaks) T "Kodda unutulan parola ve anahtarlari bulur" "Finds passwords and keys left in code" ;;
    osv-scanner) T "Acikli ve zararli paketleri bulur" "Finds vulnerable and malicious packages" ;;
    hook) T "Parola iceren commit'i durdurur" "Stops commits that contain passwords" ;;
    shield) T "Canli istekleri suzer: SQL Injection, XSS" "Filters live requests: SQL Injection, XSS" ;;
    bot-check) T "Bot mu insan mi bakar, Cloudflare Turnstile" "Tells bots from people, Cloudflare Turnstile" ;;
    login-guard) T "Kullanici adi ve parola uzunlugunu denetler" "Checks user name and password length" ;;
    fail2ban) T "Saldiran adresi yasaklar (sudo ister)" "Bans attacking addresses (needs sudo)" ;;
    gateway) T "ARP Spoofing suphesini haber verir" "Warns about possible ARP spoofing" ;;
    server) T "SSH, port, guncelleme ve hesaplara bakar" "Checks SSH, ports, updates and accounts" ;;
    device) T "Disk, Wi-Fi, ekran kilidine bakar" "Checks disk, Wi-Fi and screen lock" ;;
    link) T "Supheli adresi zararli listesinde arar" "Looks up suspicious links in a list" ;;
    restic) T "Sifreli yedek alir" "Makes encrypted backups" ;;
    autoupdate) T "Her gece gunceller, sorunda geri doner" "Updates every night, rolls back on failure" ;;
    skills) T "Yapay zeka yardimcilari icin talimatlar" "Instructions for AI assistants" ;;
    logs) T "Ne oldu, kim engellendi" "What happened, who was blocked" ;;
  esac
}

# Ana sayfada gorunen kisa ayar ozeti. Bossa parcanin ayari yoktur.
component_state() {
  case "$1" in
    opengrep) if [ "$SCAN_LEVEL" = all ]; then T "Butun bulgular" "All findings"; else T "Yalniz kesin hatalar" "Clear flaws only"; fi ;;
    restic) printf '%s\n' "${BACKUP_TARGET:-$(T "Hedef secilmedi" "No target yet")}" ;;
    shield) if [ -z "$SHIELD_BACKEND" ]; then T "Adres sorulacak" "Address will be asked"
      else echo "Port $SHIELD_PORT, $(if [ "$SHIELD_MODE" = On ]; then T "engeller" "blocks"; else T "izler" "watches"; fi)"; fi ;;
    bot-check) echo "$(if [ -n "$TURNSTILE_SITEKEY" ]; then echo Turnstile; else T "Yerlesik" "Built-in"; fi), $(if [ "$CHECK_SCOPE" = all ]; then T "butun sayfalar" "all pages"; else T "giris" "login"; fi)" ;;
    login-guard) echo "$(T "Ad" "Name") $LOGIN_USER_LENGTH, $(T "parola" "password") $LOGIN_PASS_LENGTH" ;;
    fail2ban) T "$F2B_MAXRETRY deneme, $F2B_BANTIME yasak" "$F2B_MAXRETRY attempts, $F2B_BANTIME ban" ;;
    gateway) T "$GATEWAY_MINUTES dakikada bir" "Every $GATEWAY_MINUTES min" ;;
    server) server_plan ;;
    device) if [ -n "$DEVICE_SKIP" ]; then echo "$(T "Kapali" "Off"): $DEVICE_SKIP"; else T "Hepsine bakar" "Checks all"; fi ;;
    link) if [ "$LINK_ONLINE" = yes ]; then T "Resmi liste" "Official list"; else T "Yalniz kendi listeniz" "Own list only"; fi ;;
    logs) T "$ONESHOT_LOG_DAYS gun" "$ONESHOT_LOG_DAYS days" ;;
  esac
}

# Verilen portlardan acik olanlari yazar. Ayni anda denenir: Windows'ta kapali port 2 saniye bekletir.
open_ports() {
  local p
  for p in "$@"; do ( (exec 3<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null && echo "$p" ) & done
  wait
}

has_running_shield() { [ -n "$(shield_compose ps -q waf 2>/dev/null)" ]; }

setup_opengrep() {
  choose SCAN_LEVEL "$(T "Hangi kod hatalari gosterilsin?" "Which code flaws should be shown?")" \
    all "$(T "Hepsi, olasi sorunlar da (standart)" "All, possible problems too (standard)")" \
    error "$(T "Yalniz kesin gorunenler, daha az yanlis alarm" "Only clear ones, fewer false alarms")"
}

setup_restic() {
  ask BACKUP_TARGET "$(T "Yedekler nereye yazilsin?" "Where should backups go?")" \
    "$(T "Baska bir disk onerilir. Ornek: /mnt/disk/yedek. Bos kalabilir." "Another disk is best. Example: /mnt/disk/backup. May stay empty.")"
}

setup_shield() {
  local where=host found port
  [ -z "$SHIELD_NETWORK" ] || where=docker
  choose where "$(T "Uygulamaniz nerede calisiyor?" "Where does your app run?")" \
    host "$(T "Dogrudan bu bilgisayarda" "Directly on this computer")" \
    docker "$(T "Docker'da (en guvenlisi, portu disariya acilmaz)" "In Docker (safest, its port stays closed to the outside)")"
  if [ "$where" = docker ]; then
    docker network ls --format '    - {{.Name}}' 2>/dev/null | grep -vE -- '- (bridge|host|none)$'
    ask SHIELD_NETWORK "$(T "Uygulamanin Docker agi" "Docker network of your app")" "$(T "Yukaridaki adlardan biri." "One of the names above.")"
    ask SHIELD_BACKEND "$(T "Uygulamanin agdaki adresi" "Address of the app in that network")" "$(T "Ornek" "Example"): http://app:3000"
  else
    SHIELD_NETWORK=""
    found="$(open_ports 3000 8000 5000 5173 4200 8081 80 | sort -n | head -n 1)"
    [ -n "$SHIELD_BACKEND" ] || [ -z "$found" ] || SHIELD_BACKEND="http://localhost:$found"
    ask SHIELD_BACKEND "$(T "Uygulamanizin adresi" "Address of your app")" \
      "$(if [ -n "$found" ]; then T "Calisan bir uygulama bulundu, kontrol edin." "A running app was found, please check."; else echo "$(T Ornek Example): http://localhost:3000"; fi)"
  fi
  if [ -z "$SHIELD_BACKEND" ]; then
    T "  Adres verilmedi, kalkan secilmedi." "  No address given, the shield was not selected."
    drop_component shield; return
  fi
  SHIELD_BACKEND="$(shield_backend "$SHIELD_BACKEND")"
  # Dolu bir porta kurulmasin. Kendi kalkanimiz zaten calisiyorsa port onundur.
  if [ ! -f "$SETTINGS" ] || ! grep -q '^SHIELD_BACKEND=' "$SETTINGS"; then
    port="$SHIELD_PORT"
    while [ -n "$(open_ports "$port")" ]; do port=$((port + 1)); done
    SHIELD_PORT="$port"
  fi
  echo
  show "$(T "Saldiri gorulunce" "When an attack is seen")" "$(if [ "$SHIELD_MODE" = On ]; then T "Engelle" "Block it"; else T "Yalniz kaydet" "Only log it"; fi)"
  show "$(T "Kalkanin adresi" "Shield address")" "$(shield_url)"
  show "$(T "Dakikada giris denemesi" "Login attempts per minute")" "$SHIELD_LOGIN_RATE"
  show "$(T "Kural kanali ve sikilik" "Rule channel and strictness")" "$SHIELD_CHANNEL, $SHIELD_PARANOIA"
  ! keep_defaults || return 0
  choose SHIELD_MODE "$(T "Saldiri gorulunce ne yapilsin?" "What should happen when an attack is seen?")" \
    On "$(T "Engelle (standart)" "Block it (standard)")" \
    DetectionOnly "$(T "Yalniz kaydet, canli sitede ilk gunler icin" "Only log it, for the first days on a live site")"
  while :; do
    ask SHIELD_PORT "$(T "Kalkan hangi portu dinlesin?" "Which port should the shield use?")" "$(T "Ziyaretci bu porta gelir, uygulamanin portuna degil." "Visitors use this port, not the port of your app.")"
    if has_running_shield || [ -z "$(open_ports "$SHIELD_PORT")" ]; then break; fi
    T "  Bu port dolu." "  This port is in use."
  done
  ask SHIELD_LOGIN_RATE "$(T "Bir adres dakikada kac kez giris deneyebilsin?" "How many login attempts per minute for one address?")" "$(T "Dusuk sayi parola denemesini zorlastirir. Ayni ofisten cok kisi giriyorsa yukseltin." "A low number slows guessing. Raise it if many people share one office address.")"
  choose SHIELD_CHANNEL "$(T "Kurallar ne siklikta yenilensin?" "How often should rules change?")" \
    lts "$(T "LTS: Az degisir, acik duzeltmeleri gelir (standart)" "LTS: Changes rarely, gets security fixes (standard)")" \
    current "$(T "Current: Yeni saldiri kurallari da gelir, yanlis alarm olabilir" "Current: New attack rules too, may cause false alarms")"
  choose SHIELD_PARANOIA "$(T "Ne kadar siki olsun?" "How strict should it be?")" \
    1 "$(T "Cogu site icin (standart)" "For most sites (standard)")" \
    2 "$(T "Kisisel veri tutan siteler, biraz ayar ister" "Sites with personal data, needs some tuning")" \
    3 "$(T "Cok siki, cok ayar ister" "Very strict, needs much tuning")"
  ask SHIELD_TRUSTED_PROXY "$(T "Kalkanin onunde HTTPS veren bir vekil var mi? Adresi" "Is there an HTTPS proxy in front? Its address")" "$(T "Yoksa Enter. Girilmezse butun ziyaretciler tek adres sayilir." "Press Enter if not. Without it all visitors count as one address.")"
}

ask_login_paths() {
  ask SHIELD_LOGIN_PATHS "$(T "Giris ve kayit sayfalarinin adresinde gecen kelimeler" "Words in the address of your login and sign-up pages")" \
    "$(T "Virgulle ayirin. Ornek: login,uye-ol,panel/giris" "Separate with commas. Example: login,join,admin/signin")"
}

setup_bot-check() {
  local method=builtin
  [ -z "$TURNSTILE_SITEKEY" ] || method=turnstile
  choose method "$(T "Ziyaretci nasil kontrol edilsin?" "How should visitors be checked?")" \
    builtin "$(T "Yerlesik: hesap gerekmez, basit botlari durdurur (standart)" "Built-in: no account, stops simple bots (standard)")" \
    turnstile "$(T "Cloudflare Turnstile: daha guclu, ucretsiz hesap ister" "Cloudflare Turnstile: stronger, needs a free account")"
  if [ "$method" = turnstile ]; then
    ask TURNSTILE_SITEKEY "Turnstile Site Key" "https://dash.cloudflare.com/?to=/:account/turnstile"
    ask TURNSTILE_SECRET "Turnstile Secret Key" "$(T "Yazarken gorunmez. Yalniz bu bilgisayarda saklanir." "Hidden while typing. Stored only on this computer.")" secret
  else TURNSTILE_SITEKEY=""; fi
  if [ -z "$TURNSTILE_SITEKEY" ] || [ -z "$TURNSTILE_SECRET" ]; then
    [ "$method" = builtin ] || T "  Iki anahtar da gerekli. Yerlesik kontrol kullanilacak." "  Both keys are needed. The built-in check will be used."
    TURNSTILE_SITEKEY=""; TURNSTILE_SECRET=""
  fi
  echo
  show "$(T "Nerede" "Where")" "$(if [ "$CHECK_SCOPE" = all ]; then T "Butun sayfalar" "All pages"; else T "Giris ve kayit sayfalari" "Login and sign-up pages"; fi)"
  show "$(T "Yeniden kontrol" "Check again after")" "$CHECK_MINUTES $(T dakika minutes)"
  ! keep_defaults || return 0
  choose CHECK_SCOPE "$(T "Hangi sayfalarda kontrol edilsin?" "Which pages should be checked?")" \
    login "$(T "Giris ve kayit sayfalari (standart)" "Login and sign-up pages (standard)")" \
    all "$(T "Butun sayfalar: arama motorlari ve API istemcileri de durur" "All pages: search engines and API clients are stopped too")"
  ask_login_paths
  ask CHECK_MINUTES "$(T "Gecen ziyaretci kac dakika yeniden kontrol edilmesin?" "For how many minutes is a visitor not checked again?")" "$(T "Standart 60." "Standard 60.")"
  ask CHECK_SKIP "$(T "Hic kontrol edilmeyecek adresler" "Addresses that are never checked")" "$(T "API ve webhook gibi. Ornek: /api/,/webhook. Bos kalabilir." "Such as an API or webhook. Example: /api/,/webhook. May stay empty.")"
}

setup_login-guard() {
  show "$(T "Kullanici adi uzunlugu" "User name length")" "$LOGIN_USER_LENGTH"
  show "$(T "Kullanici adi karakterleri" "User name characters")" "$(if [ "$LOGIN_USER_CHARS" = ascii ]; then T "Ingilizce harf, rakam, . _ @ + -" "English letters, digits, . _ @ + -"; else T "Butun harfler" "Any letters"; fi)"
  show "$(T "Parola uzunlugu" "Password length")" "$LOGIN_PASS_LENGTH"
  ! keep_defaults || return 0
  ask LOGIN_USER_LENGTH "$(T "Kullanici adi en az ve en cok kac karakter?" "Shortest and longest user name?")" "$(T "E-posta ile giriliyorsa ust siniri 64 altina indirmeyin. Ornek: 3-64" "Keep the upper limit at 64 or more for e-mail logins. Example: 3-64")"
  choose LOGIN_USER_CHARS "$(T "Kullanici adinda hangi karakterler olsun?" "Which characters may a user name have?")" \
    ascii "$(T "Ingilizce harf, rakam ve . _ @ + - (standart)" "English letters, digits and . _ @ + - (standard)")" \
    any "$(T "Butun harfler ve bosluk" "Any letters and spaces")"
  ask LOGIN_PASS_LENGTH "$(T "Parola en az ve en cok kac karakter?" "Shortest and longest password?")" "$(T "Alt siniri yukseltirseniz kisa parolali eski uyeler giremez. Ornek: 8-128" "If you raise the minimum, members with old short passwords cannot log in. Example: 8-128")"
  ask_login_paths
}

setup_fail2ban() {
  F2B_WEB="$(if has_component shield; then echo yes; else echo no; fi)"
  show "$(T "Yasaktan once yanlis deneme" "Failed attempts before a ban")" "$F2B_MAXRETRY"
  show "$(T "Denemelerin sayildigi sure" "Time window for attempts")" "$F2B_FINDTIME"
  show "$(T "Ilk yasak suresi" "Length of the first ban")" "$F2B_BANTIME"
  show "$(T "Kalkana saldiranlar da yasaklansin" "Also ban attackers of the shield")" "$(if [ "$F2B_WEB" = yes ]; then T Evet Yes; else T "Hayir (kalkan secilmedi)" "No (shield not selected)"; fi)"
  ! keep_defaults || return 0
  ask F2B_MAXRETRY "$(T "Kac yanlis denemede yasaklansin?" "Ban after how many failed attempts?")" "$(T "Standart 5. 3 daha sikidir ama parolasini yanlis yazan calisan da takilabilir." "Standard 5. 3 is stricter, but staff who mistype may be banned too.")"
  ask F2B_FINDTIME "$(T "Denemeler ne kadar sure icinde sayilsin?" "Count attempts within what time?")" "$(T "m dakika, h saat, d gun. Ornek: 10m" "m minutes, h hours, d days. Example: 10m")"
  ask F2B_BANTIME "$(T "Ilk yasak ne kadar sursun?" "How long is the first ban?")" "$(T "Tekrarlayanin suresi kendiliginden uzar, en cok 1 hafta. Ornek: 1h" "It grows by itself for repeat offenders, up to 1 week. Example: 1h")"
  ask F2B_ALLOW "$(T "Hic yasaklanmayacak adresler" "Addresses that are never banned")" "$(T "Ofisinizin sabit adresi gibi, virgulle ayirin. Su an bagli oldugunuz adres eklenir." "Such as your office address, separated by commas. Your current address is added.")"
  if [ "$F2B_WEB" = yes ]; then
    yes_no "$(T "Kalkana saldiranlar da yasaklansin mi?" "Also ban attackers of the shield?")" y || F2B_WEB=no
  fi
}

setup_logs() {
  ask ONESHOT_LOG_DAYS "$(T "Kayitlar kac gun saklansin?" "Keep logs for how many days?")" "$(T "Yasal yukumlulugunuz varsa ona gore yazin." "Follow your legal duties if you have any.")"
  choose ONESHOT_SYSLOG "$(T "Kayitlar sistem gunlugune de gitsin mi?" "Also send events to the system log?")" no "$(T Hayir No)" yes "$(T "Evet, merkezi kayit sunucusu icin" "Yes, for a central log server")"
}

setup_gateway() {
  choose GATEWAY_MINUTES "$(T "Gecit kac dakikada bir denetlensin?" "How often should the gateway be checked?")" \
    1 "$(T "Her dakika" "Every minute")" 5 "$(T "5 dakikada bir (standart)" "Every 5 minutes (standard)")" \
    15 "$(T "15 dakikada bir" "Every 15 minutes")" 30 "$(T "30 dakikada bir" "Every 30 minutes")"
}

setup_server() {
  if can_schedule_root; then
    choose SERVER_SCHEDULE "$(T "Denetim kendiliginden calissin mi?" "Should the check run by itself?")" \
      off "$(T "Hayir, ben calistiririm (standart)" "No, I run it myself (standard)")" daily "$(T "Her gun" "Every day")" weekly "$(T "Her pazartesi" "Every Monday")"
    [ "$SERVER_SCHEDULE" = off ] || ask SERVER_TIME "$(T "Saat kacta?" "At what time?")" "$(T "Sunucunun saatiyle. Ornek: 07:00" "In the server's time zone. Example: 07:00")"
    : "${SERVER_TIME:=07:00}"
  else
    SERVER_SCHEDULE=off
    T "  Zamanlama icin crontab ve root (veya parolasiz sudo) gerekir. Elle calistirabilirsiniz." "  A schedule needs crontab and root (or sudo without a password). You can run it by hand."
  fi
  ask SERVER_PORTS "$(T "Disariya bilerek actiginiz portlar" "Ports you opened to the outside on purpose")" "$(T "80, 443 ve SSH zaten sayilir. Ornek: 25,587. Bos kalabilir." "80, 443 and SSH are already included. Example: 25,587. May stay empty.")"
  ask SERVER_SKIP "$(T "Bakilmasini istemediginiz bolumler" "Sections you do not want checked")" "$(T "ssh, network, updates, system. Virgulle ayirin. Bos: hepsine bakar." "ssh, network, updates, system. Separate with commas. Empty: checks all.")"
}

setup_device() {
  ask DEVICE_SKIP "$(T "Bakilmasini istemediginiz bolumler" "Sections you do not want checked")" "$(T "wifi, disk, lock, startup. Virgulle ayirin. Bos: hepsine bakar." "wifi, disk, lock, startup. Separate with commas. Empty: checks all.")"
}

setup_link() {
  choose LINK_ONLINE "$(T "Resmi zararli adres listesine sorulsun mu?" "Ask the official list of malicious addresses?")" \
    yes "$(T "Evet, yalniz site adi gonderilir (standart)" "Yes, only the site name is sent (standard)")" no "$(T "Hayir, disariya hicbir sey gonderilmez" "No, nothing is sent out")"
  ask LINK_BLOCK "$(T "Her zaman tehlikeli sayilacak siteler" "Sites that always count as dangerous")" "$(T "Virgulle ayirin. Ornek: sahte-banka.com,kotu.net. Bos kalabilir." "Separate with commas. Example: fake-bank.com,bad.net. May stay empty.")"
}

# Secilip cikarilmayan, yalniz ayari olan satirlar.
always_shown() { case "$1" in server|device|link|logs) return 0 ;; *) return 1 ;; esac; }
shown_on() { always_shown "$1" || has_component "$1"; }

# Ana sayfada numarasi yazilan parca: eklenir, ayarlanir veya cikarilir.
open_component() {
  local c="$1" act=settings
  EDIT=0
  if shown_on "$c"; then
    EDIT=1
    if [ -z "$(component_state "$c")" ]; then drop_component "$c"; return; fi
    title "$(component_name "$c")"
    if ! always_shown "$c"; then
      choose act "$(T "Ne yapilsin?" "What would you like to do?")" \
        settings "$(T "Ayarlari degistir" "Change the settings")" remove "$(T "Cikar" "Remove it")" back "$(T "Geri don" "Go back")"
    fi
    case "$act" in
      back) return ;;
      remove) drop_component "$c"
        if [ "$c" = shield ]; then drop_component bot-check; drop_component login-guard; F2B_WEB=no; fi
        return ;;
    esac
  else
    add_component "$c"
    case "$c" in bot-check|login-guard) # kalkanin icinde calisirlar
      if ! has_component shield; then
        open_component shield
        has_component shield || { drop_component "$c"; return; }
        EDIT=0
      fi ;;
    esac
    [ -n "$(component_state "$c")" ] || return 0
    title "$(component_name "$c")"
  fi
  "setup_$c"
  if [ "$c" = shield ] && [ "$EDIT" = 0 ] && has_component shield && has_component fail2ban; then F2B_WEB=yes; fi
}

component_group() {
  case "$1" in
    opengrep|gitleaks|osv-scanner|hook) T "Kod" "Code" ;;
    shield|bot-check|login-guard|fail2ban) T "Canli Site ve Giris" "Live Site and Login" ;;
    gateway|server|device|link) T "Denetim" "Checks" ;;
    *) T "Yedek ve Bakim" "Backup and Maintenance" ;;
  esac
}

main_page() { # secilebilecekler
  local c n group all=()
  for c in "$@"; do
    if [ "$c" = restic ]; then [ "$(uname -s)" != Linux ] || all+=(server); all+=(device link); fi
    all+=("$c")
  done
  all+=(logs)
  while :; do
    if can_animate; then printf '\033[H\033[2J'; fi
    title "One Shot Security $(cat "$HERE/VERSION")"
    n=0; group=""
    for c in "${all[@]}"; do
      n=$((n + 1))
      if [ "$(component_group "$c")" != "$group" ]; then group="$(component_group "$c")"; printf '\n  %s\n' "$group"; fi
      printf '   [%s] %2s  %-15s %-44s %s\n' "$(if shown_on "$c"; then echo x; else echo ' '; fi)" \
        "$n" "$(component_name "$c")" "$(component_info "$c")" "$(! shown_on "$c" || component_state "$c")"
    done
    case " $* " in *" shield "*) ;; *) T "        Kalkan, Bot Kontrolu ve Giris Alanlari icin Docker gerekir." "        Shield, Bot Check and Login Fields need Docker." ;; esac
    printf '\n  %s\n  > ' "$(T "Numara: Ekle, ayarla veya cikar    A: Hepsini ekle    Enter: Kur    Q: Vazgec" "Number: Add, set up or remove    A: Add all    Enter: Install    Q: Quit")"
    read_line
    case "$REPLY" in
      "") if has_component shield && [ -z "$SHIELD_BACKEND" ]; then open_component shield; else [ -z "$ONESHOT_COMPONENTS" ] || return 0; fi ;;
      q|Q) T "  Vazgecildi, hicbir sey degismedi." "  Cancelled, nothing was changed."; exit 0 ;;
      a|A) for c in "$@"; do has_component "$c" || open_component "$c"; done ;;
      *) for n in ${REPLY//,/ }; do
           if [[ "$n" =~ ^[1-9][0-9]?$ ]] && [ "$n" -le "${#all[@]}" ]; then open_component "${all[n - 1]}"; fi
         done ;;
    esac
  done
}

wizard() {
  choose ONESHOT_LANG "Dil / Language" tr "Turkce" en "English"
  main_page "$@"
}

# --- ilerleme. step() is parcacigindan cagrilir; animate() ekrani cizer.
STEP=0; STEPS=1; STEP_FILE=""
step() {
  STEP=$((STEP + 1))
  say "[$STEP/$STEPS] $*"
  [ -z "$STEP_FILE" ] || printf '%s %s\n' "$((100 * (STEP - 1) / STEPS))" "$*" > "$STEP_FILE"
}

can_animate() { [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && [ -z "${NO_COLOR:-}" ] && [ "${ONESHOT_ANIMATION:-1}" != 0 ]; }

WALL=()
wall_row() { # ustteki satira gore yeni satir: akan karakterler
  local prev="$1" glyphs='01<>/\{}[]#$%&*+=' out="" i r chance
  for ((i = 0; i < WIDTH; i++)); do
    r=$RANDOM
    # Ustu doluysa akis %84 surer, bossa %4 yeni akis baslar.
    if [ "${prev:i:1}" = " " ]; then chance=4; else chance=84; fi
    if [ $((r % 100)) -lt "$chance" ]; then out="$out${glyphs:r % ${#glyphs}:1}"; else out="$out "; fi
  done
  ROW="$out"
}

draw() { # yuzde metin
  local i full=$((WIDTH * $1 / 100)) bar
  wall_row "${WALL[0]}"
  for ((i = ${#WALL[@]} - 1; i > 0; i--)); do WALL[i]="${WALL[i - 1]}"; done
  WALL[0]="$ROW"
  for ((i = 0; i < ${#WALL[@]}; i++)); do printf '\033[%sm%s\033[0m\033[K\n' "$(if [ "$i" = 0 ]; then echo '1;97'; elif [ "$i" -lt 6 ]; then echo 32; else echo '2;32'; fi)" "${WALL[i]}"; done
  printf -v bar '%*s' "$WIDTH" ""
  printf '\033[42m%s\033[100m%s\033[0m\033[K\n %3s%%  %s\033[K\n' "${bar:0:full}" "${bar:full}" "$1" "${2:0:WIDTH-7}"
}

animate() { # pid
  local i lines pct text
  WIDTH="$(tput cols 2>/dev/null || echo 80)"; WIDTH=$((WIDTH > 74 ? 72 : WIDTH - 2))
  printf -v ROW '%*s' "$WIDTH" ""
  for ((i = 0; i < 10; i++)); do WALL[i]="$ROW"; done
  lines=$((${#WALL[@]} + 2))
  printf '\033[?25l'
  trap 'kill "$1" 2>/dev/null; printf "\033[?25h\n"; exit 130' INT TERM
  while kill -0 "$1" 2>/dev/null; do
    read -r pct text < "$STEP_FILE" 2>/dev/null || { pct=0; text=""; }
    draw "${pct:-0}" "$text"
    printf '\033[%sA' "$lines"
    sleep 0.1
  done
  printf '\033[J\033[?25h'
  trap - INT TERM
}

logo() {
  say ""
  if can_animate; then
    sed -e 's/^/ /' -e 's/ /  /g' -e $'s/#/\033[42m  \033[0m/g' "$HERE/lib/logo.txt" | while IFS= read -r REPLY; do say "$REPLY"; sleep 0.05; done
  else sed 's/^/  /' "$HERE/lib/logo.txt"; fi
  say ""
}
