# shellcheck shell=bash
# Testlerin ortak parcasi. Gecici klasor disina yazmaz.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(mktemp -d)"
EXE=""; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) EXE=.exe ;; esac
# Kullanicinin git ayarlari (ornegin genel kancalar) ve dili sonucu etkilemesin.
export GIT_CONFIG_GLOBAL="$T/gitconfig" GIT_CONFIG_NOSYSTEM=1 ONESHOT_LANG=tr
git config --global user.email test@example.com
git config --global user.name test
git config --global init.defaultBranch main
git config --global core.autocrlf false
pass=0; fail=0

check() { # ad beklenen gelen
  if [ "$2" = "$3" ]; then pass=$((pass + 1)); printf 'ok    %s\n' "$1"
  else fail=$((fail + 1)); printf 'HATA  %s (beklenen %s, gelen %s)\n' "$1" "$2" "$3"; tail -n 30 "$T/out" 2>/dev/null
    # GitHub'da calisma sayfasinda da gorunsun.
    [ -z "${CI:-}" ] || printf '::error::%s (beklenen %s, gelen %s) %s\n' "$1" "$2" "$3" "$(tail -n 6 "$T/out" 2>/dev/null | tr '\n' '|' | cut -c1-600)"; fi
}
run() {
  "$@" > "$T/out" 2>&1; rc=$?
  # Komut dogru sonuc verse bile betik hatasi gizli kalmasin.
  if grep -qE 'unbound variable|syntax error|command not found' "$T/out"; then check "betik hatasi yok: ${*: -2}" yok "$(grep -m1 -E 'unbound variable|syntax error|command not found' "$T/out")"; fi
}
has() { if grep -q -- "$1" "$T/out"; then echo var; else echo yok; fi; }
finish() { printf '\n%s%s gecti, %s kaldi\n' "${1:-}" "$pass" "$fail"; [ "$fail" = 0 ]; }
copy_kit() { # hedef
  mkdir -p "$1"
  ( cd "$ROOT" && tar cf - --exclude=./.git --exclude=./bin --exclude=./.bin-old --exclude=./settings.conf --exclude=./monitor/logs --exclude=./shield/custom . ) | ( cd "$1" && tar xf - )
}
# Guncelleme testleri icin sahte yayin deposu.
release() { printf '%s\n' "$1" > "$REPO/VERSION"; git -C "$REPO" add -A; git -C "$REPO" commit -qm "$1"; git -C "$REPO" tag "v$1"; }
