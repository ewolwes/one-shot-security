#!/usr/bin/env bash
# tools.lock icindeki butun platformlari yayincidan yeniden indirir ve yayincinin
# kendi kaydiyla karsilastirir. CI icindir: curl, jq, gh ve gpg gerekir.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
D="${1:?indirme klasoru gerekli}"; mkdir -p "$D"
declare -A REPO=([opengrep]=opengrep/opengrep [gitleaks]=gitleaks/gitleaks [osv-scanner]=google/osv-scanner [restic]=restic/restic)
declare -A SUMS=([gitleaks]=gitleaks_SURUM_checksums.txt [osv-scanner]=osv-scanner_SHA256SUMS [restic]=SHA256SUMS)
# restic belgesindeki herkese acik GPG parmak izi
RESTIC_PARMAK_IZI=CF8F18F2844575973F79D4E191A6868BD3F7A907

for t in "${!SUMS[@]}"; do
  v="$(awk -F'\t' -v t="$t" '$1==t{print $2; exit}' "$ROOT/tools.lock")"
  curl -fsSL -o "$D/$t.sums" "https://github.com/${REPO[$t]}/releases/download/$v/${SUMS[$t]/SURUM/${v#v}}"
  if [ "$t" = restic ]; then
    curl -fsSL -o "$D/restic.asc" "https://github.com/restic/restic/releases/download/$v/SHA256SUMS.asc"
    GNUPGHOME="$(mktemp -d)"; export GNUPGHOME
    curl -fsSL https://restic.net/gpg-key-alex.asc | gpg --quiet --import
    status="$(gpg --status-fd 1 --verify "$D/restic.asc" "$D/restic.sums" 2>/dev/null)"
    grep -q "VALIDSIG.*$RESTIC_PARMAK_IZI" <<< "$status"
    echo "restic: GPG imzasi dogru"
  fi
done

while IFS=$'\t' read -r t v plat url sum; do
  case "$t" in \#*|'') continue ;; esac
  f="${url##*/}"
  case "$url" in "https://github.com/${REPO[$t]}/releases/download/$v/$f") ;; *) echo "HATA: resmi olmayan adres $url"; exit 1 ;; esac
  curl -fsSL --retry 3 -o "$D/$f" "$url"
  echo "$sum  $D/$f" | sha256sum -c --quiet
  if [ "$t" = opengrep ]; then
    gh release verify-asset "$v" "$D/$f" -R "${REPO[$t]}" >/dev/null
    how="GitHub surum imzasi"
  else
    grep -E "^$sum +\*?(\./)?$f\$" "$D/$t.sums" >/dev/null
    how="yayinci ozet dosyasi"
  fi
  echo "ok $t $v $plat ($how)"
done < "$ROOT/tools.lock"

while IFS=$'\t' read -r kanal imaj; do
  case "$kanal" in \#*|'') continue ;; esac
  etiket="${imaj#owasp/modsecurity-crs:}"; ozet="${etiket#*@}"; etiket="${etiket%@*}"
  gelen="$(curl -fsSL "https://hub.docker.com/v2/repositories/owasp/modsecurity-crs/tags/$etiket" | jq -r .digest)"
  [ "$gelen" = "$ozet" ] || { echo "HATA: $kanal imajinin ozeti Docker Hub kaydiyla ayni degil"; exit 1; }
  echo "ok kalkan $kanal $etiket (Docker Hub kaydi)"
done < "$ROOT/shield/images.lock"
