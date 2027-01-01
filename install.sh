#!/usr/bin/env bash
# One Shot Security: tek komutla kurulum (Linux, macOS, Windows Git Bash).
# Araclar yalnizca tools.lock icindeki resmi adreslerden iner; SHA-256 tutmazsa kurulmaz.
# sudo istemez, sistem dosyalarina dokunmaz. Kaldirmak icin: ./install.sh --uninstall
set -euo pipefail
umask 077

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HERE/bin"
LOCK="$HERE/tools.lock"
MARK="one-shot-security"
HOOK=1
ACTION=install
PROJECT=""

die() { printf 'HATA: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

usage() {
  cat <<'EOF'
Kullanim: ./install.sh [secenek] [proje-klasoru]
  --no-hook     git commit oncesi gizli bilgi kontrolunu kurma
  --uninstall   araclari ve kurulan git kancasini kaldir
  -h, --help    bu yardim
Proje klasoru verilmezse: bu depo .oneshot adiyla indirildiyse ust klasor kullanilir.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --no-hook) HOOK=0 ;;
    --uninstall) ACTION=uninstall ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; die "bilinmeyen secenek: $1" ;;
    *) PROJECT="$1" ;;
  esac
  shift
done

if [ -z "$PROJECT" ] && [ "$(basename "$HERE")" = ".oneshot" ]; then
  PROJECT="$(dirname "$HERE")"
fi
if [ -n "$PROJECT" ]; then
  [ -d "$PROJECT" ] || die "klasor yok: $PROJECT"
  PROJECT="$(cd "$PROJECT" && pwd)"
fi

# Projenin kendi git deposu varsa kanca dosyasinin tam yolunu yazar.
hook_path() {
  [ -n "$PROJECT" ] && command -v git >/dev/null 2>&1 || return 1
  local p
  # Ortak kanca klasoru (husky veya genel ayar) baska projeleri de etkiler: dokunma.
  [ -z "$(git -C "$PROJECT" config core.hooksPath 2>/dev/null)" ] || return 1
  p="$(git -C "$PROJECT" rev-parse --git-path hooks 2>/dev/null)" || return 1
  case "$p" in /*|?:*) ;; *) p="$PROJECT/$p" ;; esac
  printf '%s/pre-commit\n' "$p"
}

if [ "$ACTION" = uninstall ]; then
  if h="$(hook_path)" && [ -f "$h" ] && grep -q "$MARK" "$h"; then
    rm -f "$h"; say "Git kancasi kaldirildi: $h"
  fi
  rm -rf "$BIN"
  say "Araclar kaldirildi. Kalan klasoru silebilirsiniz: $HERE"
  exit 0
fi

case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=darwin ;;
  MINGW*|MSYS*|CYGWIN*) os=windows ;;
  *) die "desteklenmeyen sistem: $(uname -s)" ;;
esac
case "$(uname -m)" in
  x86_64|amd64) arch=x64 ;;
  arm64|aarch64) arch=arm64 ;;
  *) die "desteklenmeyen islemci: $(uname -m)" ;;
esac
# Windows ARM, x64 programlari oykunmeyle calistirir.
[ "$os" = windows ] && arch=x64
PLAT="$os-$arch"
EXE=""; [ "$os" = windows ] && EXE=.exe

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1" | cut -d' ' -f1
  else shasum -a 256 < "$1" | cut -d' ' -f1; fi
}

need="curl tar"
[ "$os" = windows ] || need="$need bzip2"
for c in $need; do
  command -v "$c" >/dev/null 2>&1 || die "'$c' gerekli ama kurulu degil"
done

# Git for Windows her zaman unzip icermez; Windows 10 ve 11'in kendi tar.exe'si zip acar.
unzip_to() {
  local wtar
  wtar="$(cygpath -u "${SYSTEMROOT:-C:\\Windows}")/System32/tar.exe"
  if [ -x "$wtar" ]; then "$wtar" -xf "$(cygpath -w "$1")" -C "$(cygpath -w "$2")"
  elif command -v unzip >/dev/null 2>&1; then unzip -q "$1" -d "$2"
  else die "zip acacak program bulunamadi (tar.exe veya unzip)"; fi
}

mkdir -p "$BIN"
TMP="$(mktemp -d "$BIN/.indir.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
NEW="$TMP/new"; mkdir "$NEW"

say "One Shot Security kuruluyor ($PLAT)"
count=0
while IFS=$'\t' read -r tool ver plat url sum; do
  sum="${sum%$'\r'}"
  case "$tool" in ''|\#*) continue ;; esac
  [ "$plat" = "$PLAT" ] || continue
  printf '  %-12s %-9s ' "$tool" "$ver"
  f="$TMP/${url##*/}"
  curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --retry 3 \
    --connect-timeout 20 -o "$f" "$url" || die "indirilemedi: $url"
  got="$(sha256 "$f")"
  [ "$got" = "$sum" ] || die "SHA-256 tutmadi, hicbir sey kurulmadi: $url
  beklenen $sum
  gelen    $got"
  d="$TMP/x-$tool"; mkdir "$d"
  case "$f" in
    *.tar.gz) tar -xzf "$f" -C "$d" ;;
    *.zip) unzip_to "$f" "$d" ;;
    *.bz2) bzip2 -dc "$f" > "$d/$tool" ;;
    *) mv "$f" "$d/$tool$EXE" ;;
  esac
  src="$d/$tool$EXE"
  # restic zip icinde dosya adi surum tasir (restic_0.20.0_windows_amd64.exe).
  [ -f "$src" ] || src="$(find "$d" -type f -name "$tool*$EXE" | head -n 1)"
  [ -n "$src" ] && [ -f "$src" ] || die "arsivde $tool bulunamadi"
  if [ "$tool" = opengrep ] && [ "$os" = windows ]; then
    # Windows paketi yan dosyalariyla (dll) birlikte gelir.
    cp -R "$(dirname "$src")/." "$NEW/"
  else
    mv "$src" "$NEW/$tool$EXE"
  fi
  chmod 755 "$NEW/$tool$EXE"
  rm -f "$f"
  say "SHA-256 dogru"
  count=$((count + 1))
done < "$LOCK"
[ "$count" -eq 4 ] || die "$PLAT icin 4 arac bekleniyordu, $count bulundu"

say "Araclar deneniyor"
"$NEW/opengrep$EXE" --version >/dev/null || die "opengrep calismadi"
"$NEW/gitleaks$EXE" version >/dev/null || die "gitleaks calismadi"
"$NEW/osv-scanner$EXE" --version >/dev/null || die "osv-scanner calismadi"
"$NEW/restic$EXE" version >/dev/null || die "restic calismadi"

# Once hepsi dogrulanir, sonra yerine konur: yarim kurulum kalmaz.
find "$BIN" -mindepth 1 -maxdepth 1 ! -path "$TMP" -exec rm -rf {} +
cp -R "$NEW/." "$BIN/"
( cd "$BIN" && for t in opengrep gitleaks osv-scanner restic; do
    printf '%s  %s\n' "$(sha256 "$t$EXE")" "$t$EXE"; done ) > "$TMP/sums"
mv "$TMP/sums" "$BIN/SHA256SUMS"

if [ -n "$PROJECT" ] && command -v git >/dev/null 2>&1 &&
   ex="$(git -C "$PROJECT" rev-parse --git-path info/exclude 2>/dev/null)"; then
  if [ "$HERE" = "$PROJECT/.oneshot" ]; then
    case "$ex" in /*|?:*) ;; *) ex="$PROJECT/$ex" ;; esac
    mkdir -p "$(dirname "$ex")"
    grep -qxF '.oneshot/' "$ex" 2>/dev/null || printf '.oneshot/\n' >> "$ex"
  fi
  if [ "$HOOK" = 1 ]; then
    if h="$(hook_path)" && { [ ! -e "$h" ] || grep -q "$MARK" "$h"; }; then
      mkdir -p "$(dirname "$h")"
      printf '#!/bin/sh\n# %s\nexec "%s" hook\n' "$MARK" "$HERE/oneshot" > "$h"
      chmod 755 "$h"
      say "Git kancasi kuruldu: her commit oncesi gizli bilgi aranir"
    else
      say "Mevcut git kancaniza dokunulmadi. Icine su satiri ekleyebilirsiniz:"
      say "  \"$HERE/oneshot\" hook"
    fi
  fi
fi

say ""
say "Kurulum tamam. Simdi:"
say "  \"$HERE/oneshot\" scan \"${PROJECT:-proje-klasoru}\""
