# shellcheck shell=bash
# Supheli baglanti sorgusu: T.C. Siber Guvenlik Baskanligi'nin zararli adres listesi.
# Yalniz site adi gonderilir; baglantinin kendisi acilmaz ve gonderilmez.
LINK_API="https://siberguvenlik.gov.tr/api/address/index"

# Tarayicinin gercekten gidecegi site adi: https://banka.com@kotu.com/x -> kotu.com
link_host() {
  local h="${1#*://}"
  h="${h%%[/?#\\]*}"; h="${h##*@}"; h="${h%%:*}"; h="${h%.}"
  printf '%s' "$h" | tr '[:upper:]' '[:lower:]'
}

link_lookup() { # site adi : listede varsa yazar. 0 tamam, 1 sorgulanamadi, 2 liste cok uzun
  local page=1 pages=1 ans
  while [ "$page" -le "$pages" ]; do
    [ "$page" -le 10 ] || return 2
    ans="$(curl -fsS --proto '=https' --max-time 20 -G --data-urlencode "q=$1" -d "page=$page" "$LINK_API")" || return 1
    pages="$(sed -nE 's/.*"pageCount":([0-9]+).*/\1/p' <<< "$ans")"
    [ -n "$pages" ] || return 1
    # Arama "icinde gecen" her adresi dondurur; yalniz ayni site veya onun bir sayfasi sayilir.
    grep -oE '"url":"[^"]*"' <<< "$ans" | sed -e 's/^"url":"//' -e 's/"$//' -e 's#\\/#/#g' |
      awk -v s="$1" '$0==s || index($0, s "/")==1'
    page=$((page + 1))
  done
}

cmd_link() {
  local link="${1:-}" host site page hits="" part rc full=1
  [ -n "$link" ] || { usage link; exit 2; }
  host="$(link_host "$link")"
  page="${link#*://}"; page="${page##*@}"
  [[ "$host" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?\.[a-z0-9-]+$ ]] ||
    die "$(T "Gecerli bir adres degil, ya da icinde Ingilizce olmayan harf var" "Not a valid address, or it contains non-English letters")"
  say "$(T "Gidilecek site" "Site it leads to"): $host"
  case "${link#*://}" in *@*) info "$(T "Adreste @ var: soldaki ad sizi yaniltmak icin olabilir" "The address contains @: the name on the left may be there to fool you")" ;; esac
  case "$host" in
    bit.ly|t.co|tinyurl.com|is.gd|cutt.ly|goo.su|t.ly|rb.gy|shorturl.at)
      die "$(T "Kisaltilmis adres asil siteyi gizler, sorgulanamaz. Acmayin, kurumun adresini kendiniz yazin" "A shortened address hides the real site and cannot be checked. Do not open it, type the official address yourself")" ;;
    xn--*|*.xn--*) info "$(T "Baska alfabeden, benzer gorunen harfler iceriyor" "Contains look-alike letters from another alphabet")" ;;
  esac
  [[ ! "$host" =~ ^[0-9.]+$ ]] || info "$(T "Ad yerine IP adresi kullaniyor" "Uses an IP address instead of a name")"

  # Once kendi engel listeniz: site veya alt alan adi.
  for site in ${LINK_BLOCK//,/ }; do
    case "$host" in "$site"|*".$site")
      say "  [$(T TEHLIKELI DANGEROUS)] $(T "Kendi engel listenizde" "On your own block list"): $site"; return 1 ;;
    esac
  done
  [ "$LINK_ONLINE" = yes ] || die "$(T "Resmi liste sorgusu ayarla kapatildi; yalniz kendi listenize bakildi, sonuc yok" "The official list is turned off in the settings; only your own list was checked, no result")"

  # Alt alan adi listede yoksa ust alan adina da bakilir (com.tr gibi ortak uzantilar haric).
  site="$host"
  while :; do
    part="$(link_lookup "$site")"; rc=$?
    [ "$rc" != 1 ] || die "$(T "Liste sorgulanamadi, sonuc yok" "The list could not be reached, no result")"
    [ "$rc" != 2 ] || full=0
    # Ust alan adinda yalniz sitenin kendisi sayilir, baskasinin sayfasi sayilmaz.
    [ "$site" = "$host" ] || part="$(grep -xF "$site" <<< "$part")"
    hits="$part"
    [ -z "$hits" ] || break
    [[ ! "$host" =~ ^[0-9.]+$ && "${site#*.}" == *.* ]] || break
    site="${site#*.}"
    [[ ! "$site" =~ ^(com|net|org|gov|edu|bel|gen|web|info|av|dr|biz|k12|co|ac)\.[a-z]{2}$ ]] || break
  done
  if [ -n "$hits" ]; then
    if grep -qxF "$site" <<< "$hits" || awk -v l="$page" 'index(l, $0)==1{f=1} END{exit !f}' <<< "$hits"; then
      say "  [$(T TEHLIKELI DANGEROUS)] $(T "Resmi zararli adres listesinde. Acmayin, bilgi girmeyin" "On the official list of malicious addresses. Do not open it or enter any data")"
    else
      say "  [$(T SUPHELI SUSPICIOUS)] $(T "Bu sitenin baska bir sayfasi zararli adres listesinde" "Another page of this site is on the list of malicious addresses"): $(head -n 1 <<< "$hits")"
    fi
    return 1
  fi
  [ "$full" = 1 ] || die "$(T "Liste tamamen okunamadi, sonuc yok" "The list could not be read completely, no result")"
  say "  $(T "Listede yok. Bu, guvenli demek degildir: yeni sahte siteler listeye sonradan girer." "Not on the list. This does not mean it is safe: new fake sites are listed later.")"
  T "  Kurumun adresini kendiniz yazin veya kayitli numarasindan arayin." "  Type the official address yourself or call the number you already know."
}
