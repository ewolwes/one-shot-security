# shellcheck shell=bash
# Kurulum sorulari ve ilerleme animasyonu. Her soruda Enter standart degeri kabul eder.

read_line() { IFS= read -r REPLY || die "$(T "yanit alinamadi, kurulum durdu" "no answer, setup stopped")"; REPLY="${REPLY%$'\r'}"; }

yes_no() { # soru, standart (y|n)
  while :; do
    printf '%s [%s] ' "$1" "$(if [ "$2" = y ]; then T E/h Y/n; else T e/H y/N; fi)"
    read_line
    case "${REPLY:-$2}" in e|E|y|Y) return 0 ;; h|H|n|N) return 1 ;; esac
  done
}

ask() { # AYAR soru aciklama : deger yazilir
  printf '\n%s\n  %s\n' "$2" "$3"
  while :; do
    printf '  [%s] > ' "${!1}"
    read_line
    [ "$REPLY" != - ] || { printf -v "$1" '%s' ""; return; }
    if [ -z "$REPLY" ] || valid_setting "$1" "$REPLY"; then break; fi
    T "  Bu deger uygun degil, tekrar yazin." "  That value is not valid, try again."
  done
  [ -z "$REPLY" ] || printf -v "$1" '%s' "$REPLY"
}

choose() { # AYAR soru deger aciklama [deger aciklama ...]
  local key="$1" i=0 def=1 values=""
  printf '\n%s\n' "$2"
  shift 2
  while [ $# -gt 1 ]; do
    i=$((i + 1)); values="$values $1"
    [ "$1" != "${!key}" ] || def=$i
    printf '  %s) %s\n' "$i" "$2"
    shift 2
  done
  while :; do
    printf '  [%s] > ' "$def"
    read_line
    if [[ "${REPLY:-$def}" =~ ^[1-9]$ ]] && [ "${REPLY:-$def}" -le "$i" ]; then break; fi
  done
  # shellcheck disable=SC2086
  set -- $values
  shift "$((${REPLY:-$def} - 1))"
  printf -v "$key" '%s' "$1"
}

keep_defaults() { yes_no "$(T "Bu ayarlar uygun mu?" "Are these settings fine?")" y; }
title() { printf '\n--- %s ---\n' "$1"; }

component_info() {
  case "$1" in
    opengrep) T "Kod hatasi arar: SQL Injection, XSS, komut enjeksiyonu" "Finds code flaws: SQL Injection, XSS, command injection" ;;
    gitleaks) T "Koda yazilmis parola ve anahtarlari bulur" "Finds passwords and keys left in code" ;;
    osv-scanner) T "Acikli ve zararli paketleri bulur" "Finds vulnerable and malicious packages" ;;
    restic) T "Sifreli yedek: fidye yazilimina karsi" "Encrypted backups against ransomware" ;;
    hook) T "Parola iceren commit'i durdurur (git kancasi)" "Stops commits that contain passwords (git hook)" ;;
    shield) T "Canli kalkan: SQL Injection, XSS, parola denemesi (WAF, Docker)" "Live shield: SQL Injection, XSS, password guessing (WAF, Docker)" ;;
    fail2ban) T "Saldiran adresi yasaklar: SSH ve web (sudo ister)" "Bans attacking addresses: SSH and web (needs sudo)" ;;
    autoupdate) T "Her gece kendini gunceller, sorun olursa geri doner" "Updates itself every night, rolls back on failure" ;;
    skills) T "Yapay zeka yardimcilari icin hazir talimatlar" "Ready-made instructions for AI assistants" ;;
  esac
}

pick_components() { # secilebilecekler
  local n c all="$*"
  while :; do
    printf '\n%s\n' "$(T "Neler kurulsun? Numara yazin: ekler veya cikarir. a: hepsi  Enter: devam" "What should be installed? Type numbers to add or remove. a: all  Enter: continue")"
    n=0
    for c in $all; do
      n=$((n + 1))
      printf '  [%s] %s  %-12s %s\n' "$(if has_component "$c"; then echo x; else echo ' '; fi)" "$n" "$c" "$(component_info "$c")"
    done
    printf '> '
    read_line
    case "$REPLY" in
      "") [ -n "$ONESHOT_COMPONENTS" ] && return ;;
      a|A) ONESHOT_COMPONENTS="${all// /,}" ;;
      *) n=0
         for c in $all; do
           n=$((n + 1))
           case " ${REPLY//,/ } " in *" $n "*) if has_component "$c"; then drop_component "$c"; else add_component "$c"; fi ;; esac
         done ;;
    esac
  done
}

# Verilen portlardan acik olanlari yazar. Ayni anda denenir: Windows'ta kapali port 2 saniye bekletir.
open_ports() {
  local p
  for p in "$@"; do ( (exec 3<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null && echo "$p" ) & done
  wait
}

setup_scan() {
  title "$(T "Tarama" "Scan")"
  T "  Kod hatalari: hepsi (kesin ve olasi)" "  Code flaws: all (certain and possible)"
  keep_defaults || choose SCAN_LEVEL "$(T "Hangi kod hatalari gosterilsin?" "Which code flaws should be shown?")" \
    all "$(T "Hepsi: olasi sorunlar da (standart)" "All: possible problems too (standard)")" \
    error "$(T "Yalniz kesin gorunenler: daha az yanlis alarm" "Only clear ones: fewer false alarms")"
}

setup_backup() {
  title "$(T "Yedek" "Backup")"
  ask BACKUP_TARGET "$(T "Yedekler nereye yazilsin?" "Where should backups go?")" \
    "$(T "Baska bir disk onerilir. Ornek: /mnt/disk/yedek. Bos birakabilirsiniz." "Another disk is best. Example: /mnt/disk/backup. You can leave it empty.")"
}

setup_shield() {
  local where=host found port
  title "$(T "Kalkan: SQL Injection, XSS, parola denemesi" "Shield: SQL Injection, XSS, password guessing")"
  [ -z "$SHIELD_NETWORK" ] || where=docker
  choose where "$(T "Uygulamaniz nerede calisiyor?" "Where does your app run?")" \
    host "$(T "Dogrudan bu bilgisayarda" "Directly on this computer")" \
    docker "$(T "Docker'da (en guvenlisi: portu disariya hic acilmaz)" "In Docker (safest: its port is never opened to the outside)")"
  if [ "$where" = docker ]; then
    docker network ls --format '  - {{.Name}}' 2>/dev/null | grep -vE -- '- (bridge|host|none)$'
    ask SHIELD_NETWORK "$(T "Uygulamanin Docker agi" "The Docker network of your app")" "$(T "Yukaridaki adlardan biri" "One of the names above")"
    ask SHIELD_BACKEND "$(T "Uygulamanin agdaki adresi" "Address of the app in that network")" "$(T "Ornek" "Example"): http://app:3000"
  else
    SHIELD_NETWORK=""
    found="$(open_ports 3000 8000 5000 5173 4200 8081 80 | sort -n | head -n 1)"
    [ -n "$SHIELD_BACKEND" ] || [ -z "$found" ] || SHIELD_BACKEND="http://localhost:$found"
    ask SHIELD_BACKEND "$(T "Uygulamanizin adresi" "Address of your app")" \
      "$(if [ -n "$found" ]; then T "Calisan bir uygulama bulundu, kontrol edin." "A running app was found, please check."; else T "Ornek" "Example"; echo "  http://localhost:3000"; fi)"
  fi
  if [ -z "$SHIELD_BACKEND" ]; then
    T "  Adres verilmedi, kalkan atlandi. Sonra: oneshot shield http://localhost:3000" "  No address, shield skipped. Later: oneshot shield http://localhost:3000"
    drop_component shield; return
  fi
  SHIELD_BACKEND="$(shield_backend "$SHIELD_BACKEND")"
  # Dolu bir porta kurulmasin. Kendi kalkanimiz zaten calisiyorsa port onundur.
  if [ ! -f "$SETTINGS" ] || ! grep -q '^SHIELD_BACKEND=' "$SETTINGS"; then
    port="$SHIELD_PORT"
    while [ -n "$(open_ports "$port")" ]; do port=$((port + 1)); done
    SHIELD_PORT="$port"
  fi
  printf '\n  %s: %s\n' "$(T "Davranis" "Behaviour")" "$(if [ "$SHIELD_MODE" = On ]; then T "saldiriyi engelle" "block attacks"; else T "yalniz izle" "watch only"; fi)"
  printf '  %s: %s\n' "$(T "Acilacak adres" "Listens on")" "$(shield_url)"
  printf '  %s: %s\n' "$(T "Giris denemesi siniri (adres basina, dakikada)" "Login attempts per address per minute")" "$SHIELD_LOGIN_RATE"
  printf '  %s: %s   %s: %s\n' "$(T "Kural kanali" "Rule channel")" "$SHIELD_CHANNEL" "$(T "Sikilik" "Strictness")" "$SHIELD_PARANOIA"
  ! keep_defaults || return 0
  choose SHIELD_MODE "$(T "Saldiri gorulunce ne yapilsin?" "What should happen when an attack is seen?")" \
    On "$(T "Engelle (standart)" "Block it (standard)")" \
    DetectionOnly "$(T "Yalniz kaydet: canli sitede ilk gunler icin" "Only log it: for the first days on a live site")"
  while :; do
    ask SHIELD_PORT "$(T "Kalkan hangi portu dinlesin?" "Which port should the shield use?")" "$(T "Ziyaretci bu porta gelir, uygulamanin portuna degil." "Visitors use this port, not the app's port.")"
    if has_running_shield || [ -z "$(open_ports "$SHIELD_PORT")" ]; then break; fi
    T "  Bu port dolu." "  This port is in use."
  done
  ask SHIELD_LOGIN_RATE "$(T "Bir adres dakikada kac kez giris deneyebilsin?" "How many login attempts per minute for one address?")" "$(T "Dusuk sayi parola denemesini zorlastirir. Ayni ofisten cok kisi giriyorsa yukseltin." "A low number slows guessing. Raise it if many people share one office address.")"
  choose SHIELD_CHANNEL "$(T "Kurallar ne siklikta yenilensin?" "How often should rules change?")" \
    lts "$(T "lts: az degisir, acik duzeltmeleri gelir (standart)" "lts: changes rarely, gets security fixes (standard)")" \
    current "$(T "current: yeni saldiri kurallari da gelir, yanlis alarm olabilir" "current: new attack rules too, may cause false alarms")"
  choose SHIELD_PARANOIA "$(T "Ne kadar siki olsun?" "How strict should it be?")" \
    1 "$(T "1: cogu site icin (standart)" "1: for most sites (standard)")" \
    2 "$(T "2: kisisel veri tutan siteler, biraz ayar ister" "2: sites with personal data, needs some tuning")" \
    3 "$(T "3: cok siki, cok ayar ister" "3: very strict, needs much tuning")"
  ask SHIELD_TRUSTED_PROXY "$(T "Kalkanin onunde HTTPS veren bir vekil var mi? Adresi" "Is there an HTTPS proxy in front? Its address")" "$(T "Yoksa Enter. Girilmezse butun ziyaretciler tek adres sayilir." "Press Enter if not. Without it all visitors count as one address.")"
}
has_running_shield() { [ -n "$(shield_compose ps -q waf 2>/dev/null)" ]; }

setup_fail2ban() {
  title "fail2ban"
  F2B_WEB="$(if has_component shield; then echo yes; else echo no; fi)"
  say "  $(T "Kac yanlis denemede yasaklansin" "Failed attempts before a ban"): $F2B_MAXRETRY   $(T "Ne kadar surede" "Within"): $F2B_FINDTIME   $(T "Yasak suresi" "Ban time"): $F2B_BANTIME"
  say "  $(T "Kalkana saldiranlari da yasakla" "Also ban attackers of the shield"): $(if [ "$F2B_WEB" = yes ]; then T evet yes; else T "hayir (kalkan secilmedi)" "no (shield not selected)"; fi)"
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
  title "$(T "Kayitlar" "Logs")"
  say "  $(T "Saklama suresi" "Kept for"): $ONESHOT_LOG_DAYS $(T gun days)   syslog: $ONESHOT_SYSLOG"
  ! keep_defaults || return 0
  ask ONESHOT_LOG_DAYS "$(T "Kayitlar kac gun saklansin?" "Keep logs for how many days?")" "$(T "Yasal yukumlulugunuz varsa ona gore yazin." "Follow your legal duties if you have any.")"
  choose ONESHOT_SYSLOG "$(T "Kayitlar sistem gunlugune de gitsin mi? (merkezi log sunucusu icin)" "Also send events to the system log? (for a central log server)")" no "$(T Hayir No)" yes "$(T Evet Yes)"
}

wizard() { # secilebilecekler
  choose ONESHOT_LANG "Dil / Language" tr "Turkce" en "English"
  pick_components "$@"
  if has_component opengrep; then setup_scan; fi
  if has_component restic; then setup_backup; fi
  if has_component shield; then setup_shield; fi
  if has_component fail2ban; then setup_fail2ban; fi
  setup_logs
  title "$(T Ozet Summary)"
  say "  ${ONESHOT_COMPONENTS//,/  }"
  yes_no "$(T "Kurulum baslasin mi?" "Start the installation?")" y || { T "Vazgecildi, hicbir sey degismedi." "Cancelled, nothing was changed."; exit 0; }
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
