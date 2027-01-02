#!/usr/bin/env bash
# One Shot Security: tek komutla kurulum (Linux, macOS, Windows Git Bash).
# Araclar yalnizca tools.lock icindeki resmi adreslerden iner; SHA-256 tutmazsa kurulmaz.
# fail2ban secilmedikce sudo istemez ve sistem dosyalarina dokunmaz.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for f in common log shield setup; do
  # shellcheck source=/dev/null
  . "$HERE/lib/$f.sh"
done

ACTION=install ASK=auto PROJECT="" WITH="" WITHOUT=""
usage() {
  T "Kullanim: ./install.sh [secenek] [proje-klasoru]
  (seceneksiz)        sorularla kurulum
  --yes               soru sormadan standart ayarlarla kur
  --with a,b          parca ekle: shield, bot-check, login-guard, fail2ban, gateway, autoupdate, skills
  --without a,b       parca cikar: opengrep, gitleaks, osv-scanner, restic, hook
  --uninstall         kurulan her seyi kaldir
Butun ayarlar: oneshot help setup" "Usage: ./install.sh [option] [project-folder]
  (no option)         guided setup
  --yes               install with standard settings, no questions
  --with a,b          add parts: shield, bot-check, login-guard, fail2ban, gateway, autoupdate, skills
  --without a,b       leave parts out: opengrep, gitleaks, osv-scanner, restic, hook
  --uninstall         remove everything that was installed
All settings: oneshot help setup"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) ASK=no ;;
    --setup) ASK=yes ;;
    --tools-only) ACTION=tools; ASK=no ;;
    --uninstall) ACTION=uninstall ;;
    --with|--without) [ $# -gt 1 ] || { usage >&2; exit 2; }
      if [ "$1" = --with ]; then WITH="$2"; else WITHOUT="$2"; fi; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; exit 2 ;;
    *) PROJECT="$1" ;;
  esac
  shift
done

FIRST=0; [ -f "$SETTINGS" ] || FIRST=1
settings_load
if [ -z "$PROJECT" ] && [ "$(basename "$HERE")" = .oneshot ]; then PROJECT="$(dirname "$HERE")"; fi
if [ -n "$PROJECT" ]; then
  [ -d "$PROJECT" ] || die "$(T "Klasor yok" "No such folder"): $PROJECT"
  PROJECT="$(cd "$PROJECT" && pwd)"
fi

# --- git kancasi
git_file() { # projedeki git dosyasinin tam yolu
  local p
  p="$(git -C "$PROJECT" rev-parse --git-path "$1")"
  case "$p" in /*|?:*) printf '%s\n' "$p" ;; *) printf '%s/%s\n' "$PROJECT" "$p" ;; esac
}
in_git() { [ -n "$PROJECT" ] && command -v git >/dev/null 2>&1 && git -C "$PROJECT" rev-parse --git-dir >/dev/null 2>&1; }

hook_install() {
  local h
  in_git || { T "Proje bir git deposu degil, kanca atlandi." "The project is not a git repository, hook skipped."; drop_component hook; return; }
  h="$(git_file hooks/pre-commit)"
  # Ortak kanca klasoru (husky veya genel ayar) baska projeleri de etkiler: dokunma.
  if [ -n "$(git -C "$PROJECT" config core.hooksPath)" ] || { [ -e "$h" ] && ! grep -q one-shot-security "$h"; }; then
    say "$(T "Mevcut git kancaniza dokunulmadi. Icine ekleyebilirsiniz" "Your existing git hook was left alone. You can add"): \"$HERE/oneshot\" hook"
    drop_component hook; return
  fi
  mkdir -p "$(dirname "$h")"
  printf '#!/bin/sh\n# one-shot-security\nexec "%s" hook\n' "$HERE/oneshot" > "$h"
  chmod 755 "$h"
}

hook_remove() {
  local h
  in_git || return 0
  h="$(git_file hooks/pre-commit)"
  if [ -f "$h" ] && grep -q one-shot-security "$h"; then rm -f "$h"; fi
}

if [ "$ACTION" = uninstall ]; then
  [ "$SERVER_SCHEDULE" = off ] || bash "$HERE/oneshot" server off
  for c in autoupdate gateway fail2ban shield; do
    if has_component "$c"; then
      case "$c" in shield) a=stop ;; *) a=off ;; esac
      bash "$HERE/oneshot" "$c" "$a" || say "$c: $(T "kaldirilamadi" "could not be removed")"
    fi
  done
  hook_remove
  if [ -n "$PROJECT" ] && has_component skills; then rm -rf "$PROJECT"/.agents/skills/oneshot-*; fi
  rm -rf "$BIN" "$SETTINGS"
  say "$(T "Kaldirildi. Kayitlar ve kalan dosyalar icin bu klasoru silebilirsiniz" "Removed. You can delete this folder with its logs"): $HERE"
  exit 0
fi

# --- platform
case "$(uname -s)" in
  Linux) PLAT=linux ;;
  Darwin) PLAT=darwin ;;
  MINGW*|MSYS*|CYGWIN*) PLAT=windows ;;
  *) die "$(uname -s)" ;;
esac
case "$PLAT:$(uname -m)" in
  windows:*|*:x86_64|*:amd64) PLAT="$PLAT-x64" ;; # Windows ARM, x64 programlari oykunmeyle calistirir
  *:arm64|*:aarch64) PLAT="$PLAT-arm64" ;;
  *) die "$(uname -m)" ;;
esac

# --- secim
CHOICES="opengrep gitleaks osv-scanner"
if in_git; then CHOICES="$CHOICES hook"; fi
if docker compose version >/dev/null 2>&1; then CHOICES="$CHOICES shield bot-check login-guard"; fi
if fail2ban_possible; then CHOICES="$CHOICES fail2ban"; fi
if [ "${PLAT%%-*}" = linux ] && command -v crontab >/dev/null 2>&1 && command -v ip >/dev/null 2>&1; then CHOICES="$CHOICES gateway"; fi
CHOICES="$CHOICES restic"
if [ -n "$EXE" ] || command -v crontab >/dev/null 2>&1; then CHOICES="$CHOICES autoupdate"; fi
if [ -n "$PROJECT" ]; then CHOICES="$CHOICES skills"; fi
if [ "$FIRST" = 1 ] && in_git; then add_component hook; fi

OLD="$ONESHOT_COMPONENTS"
for c in ${WITH//,/ }; do
  case " $CHOICES " in *" $c "*) add_component "$c" ;; *) die "$(T "Bu makinede kurulamaz" "Not available on this machine"): $c" ;; esac
done
for c in ${WITHOUT//,/ }; do drop_component "$c"; done
# Bot kontrolu ve giris alanlari kalkanin icinde calisir.
if [[ ",$WITH," == *,bot-check,* || ",$WITH," == *,login-guard,* ]]; then add_component shield; fi
if [ "$ASK" = yes ] || { [ "$ASK" = auto ] && [ -t 0 ]; }; then
  # shellcheck disable=SC2086
  wizard $CHOICES
elif has_component shield && [[ ",$WITH," == *,fail2ban,* ]]; then F2B_WEB=yes
fi
if has_component shield && [ -z "$SHIELD_BACKEND" ]; then die "$(T "Kalkan icin uygulama adresi gerekli" "The shield needs the address of your app"): SHIELD_BACKEND=http://localhost:3000"; fi
if has_component shield; then SHIELD_BACKEND="$(shield_backend "$SHIELD_BACKEND")"; fi
if ! has_component shield; then drop_component bot-check; drop_component login-guard; fi
if has_component hook && ! has_component gitleaks; then drop_component hook; fi

# --- araclar
unzip_to() {
  # Git for Windows her zaman unzip icermez; Windows 10 ve 11'in kendi tar.exe'si zip acar.
  local wtar
  wtar="$(cygpath -u "${SYSTEMROOT:-C:\\Windows}")/System32/tar.exe"
  if [ -x "$wtar" ]; then "$wtar" -xf "$(cygpath -w "$1")" -C "$(cygpath -w "$2")"; else unzip -q "$1" -d "$2"; fi
}

install_tools() {
  local tool ver plat url sum f d src old
  mkdir -p "$BIN"
  TMP="$(mktemp -d "$BIN/.tmp.XXXXXX")"
  trap 'rm -rf "$TMP"' EXIT
  mkdir "$TMP/new"
  while IFS=$'\t' read -r tool ver plat url sum; do
    sum="${sum%$'\r'}"
    if [ "$plat" != "$PLAT" ] || ! has_component "$tool"; then continue; fi
    step "$(component_name "$tool") ${ver#v}"
    # Ayni surum saglamsa yeniden indirilmez.
    old="$(awk -F'\t' -v t="$tool" -v s="$sum" '$1==t && $2==s{print $3}' "$BIN/installed" 2>/dev/null || true)"
    if [ -n "$old" ] && [ -f "$BIN/$tool$EXE" ] && [ "$(sha256 "$BIN/$tool$EXE")" = "$old" ]; then
      printf '%s\t%s\t%s\n' "$tool" "$sum" "$old" >> "$TMP/installed"
      continue
    fi
    f="$TMP/${url##*/}"
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 20 -o "$f" "$url" ||
      die "$(T "Indirilemedi" "Download failed"): $url"
    [ "$(sha256 "$f")" = "$sum" ] || die "$(T "SHA-256 tutmadi, hicbir sey kurulmadi" "SHA-256 mismatch, nothing was installed"): $url"
    d="$TMP/x-$tool"; mkdir "$d"
    case "$f" in
      *.tar.gz) tar -xzf "$f" -C "$d" ;;
      *.zip) unzip_to "$f" "$d" ;;
      *.bz2) bzip2 -dc "$f" > "$d/$tool" ;;
      *) mv "$f" "$d/$tool$EXE" ;;
    esac
    # restic zip icinde dosya adi surum tasir; Windows opengrep yan dosyalariyla gelir.
    src="$(find "$d" -type f -name "$tool*$EXE" | head -n 1)"
    [ -n "$src" ] || die "$tool: $(T "arsivde bulunamadi" "not found in the archive")"
    if [ "$tool$EXE" = opengrep.exe ]; then cp -R "$(dirname "$src")/." "$TMP/new/"; else mv "$src" "$TMP/new/$tool$EXE"; fi
    chmod 755 "$TMP/new/$tool$EXE"
    case "$tool" in gitleaks|restic) src=version ;; *) src=--version ;; esac
    "$TMP/new/$tool$EXE" "$src" >/dev/null || die "$tool: $(T "calismadi" "did not run")"
    printf '%s\t%s\t%s\n' "$tool" "$sum" "$(sha256 "$TMP/new/$tool$EXE")" >> "$TMP/installed"
  done < "$HERE/tools.lock"
  # Once hepsi dogrulanir, sonra yerine konur: yarim kurulum kalmaz.
  for tool in $TOOLS; do
    if [ -e "$TMP/new/$tool$EXE" ] || ! has_component "$tool"; then rm -f "$BIN/$tool$EXE"; fi
  done
  cp -R "$TMP/new/." "$BIN/"
  if [ -f "$TMP/installed" ]; then mv "$TMP/installed" "$BIN/installed"; else rm -f "$BIN/installed"; fi
  rm -rf "$TMP"; trap - EXIT
}

# Istege bagli parcalarin hatasi araclari geri almaz; sonda bildirilir.
part() { # bilesen acma-komutu kapatma-komutu
  local c="$1" on="$2" off="$3"
  if has_component "$c"; then
    step "$(component_name "$c")"
    # shellcheck disable=SC2086
    bash "$HERE/oneshot" $on || { FAILED=1; say "$c: $(T "kurulamadi" "could not be set up")"; }
  elif [[ ",$OLD," == *",$c,"* ]]; then
    # shellcheck disable=SC2086
    bash "$HERE/oneshot" $off || FAILED=1
  fi
}

install_all() {
  local ex
  FAILED=0
  install_tools
  if in_git && [ "$HERE" = "$PROJECT/.oneshot" ]; then
    ex="$(git_file info/exclude)"
    mkdir -p "$(dirname "$ex")"
    grep -qxF '.oneshot/' "$ex" 2>/dev/null || printf '.oneshot/\n' >> "$ex"
  fi
  if has_component hook; then step "$(component_name hook)"; hook_install; else hook_remove; fi
  settings_save
  part shield "shield restart" "shield stop"
  part fail2ban "fail2ban on" "fail2ban off"
  part gateway "gateway on" "gateway off"
  if [ "$SERVER_SCHEDULE" != off ]; then bash "$HERE/oneshot" server on || FAILED=1
  elif [[ "$(crontab -l 2>/dev/null)" == *"# one-shot-server $HERE"* ]]; then bash "$HERE/oneshot" server off || FAILED=1; fi
  part autoupdate "autoupdate on" "autoupdate off"
  if has_component skills; then step "$(component_name skills)"; bash "$HERE/oneshot" skills "$PROJECT/.agents/skills" || FAILED=1; fi
  return "$FAILED"
}

[ "$ACTION" = install ] || { install_tools; exit 0; }
for c in curl tar $(if [ -z "$EXE" ] && has_component restic; then echo bzip2; fi); do
  command -v "$c" >/dev/null 2>&1 || die "$(T "Gerekli program yok" "Required program is missing"): $c"
done
STEPS="$(printf '%s' "$ONESHOT_COMPONENTS" | tr ',' '\n' | grep -cvE '^(bot-check|login-guard)?$' || true)"
START="$(date +%s)"
LOGFILE="$LOGS/install/$(date -u +%Y-%m-%dT%H%M%SZ)-$$.log"
mkdir -p "$LOGS/install"
if has_component fail2ban && [ "$(id -u)" != 0 ]; then
  T "Fail2ban icin yonetici parolasi istenebilir." "You may be asked for the admin password for fail2ban."
  sudo -v || die sudo
  export ONESHOT_QUIET_SUDO=1
fi

set +e
if can_animate; then
  STEP_FILE="$(mktemp)"
  ( set -e; install_all ) > "$LOGFILE" 2>&1 < /dev/null &
  animate $!; wait $!; rc=$?
  rm -f "$STEP_FILE"
  grep -v '^\[[0-9]*/[0-9]*\]' "$LOGFILE"
else
  ( set -e; install_all ) 2>&1 < /dev/null | tee "$LOGFILE"; rc="${PIPESTATUS[0]}"
fi
log_event install "$rc" "$(($(date +%s) - START))" "install/$(basename "$LOGFILE")" "$ONESHOT_COMPONENTS"
if [ "$rc" != 0 ]; then
  T "Kurulum tamamlanamadi. Ayrinti:" "The installation did not finish. Details:"; say "  $LOGFILE"
  exit "$rc"
fi
logo
settings_load
say "$(T "Kurulum tamam" "Installation complete"): $(($(date +%s) - START)) $(T saniye seconds)"
say "  \"$HERE/oneshot\" scan \"${PROJECT:-.}\""
say "  \"$HERE/oneshot\" help"
