#!/usr/bin/env bash
# Kurulu araclarla uctan uca test. Once ./install.sh calistirin. Gecici klasor disina yazmaz.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
EXE=""; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) EXE=.exe ;; esac
# Kullanicinin genel git ayari (ornegin genel kancalar) sonucu etkilemesin.
export GIT_CONFIG_GLOBAL="$T/gitconfig" GIT_CONFIG_NOSYSTEM=1; : > "$GIT_CONFIG_GLOBAL"
pass=0; fail=0
check() { # ad beklenen gelen
  if [ "$2" = "$3" ]; then pass=$((pass+1)); printf 'ok    %s\n' "$1"
  else fail=$((fail+1)); printf 'HATA  %s (beklenen %s, gelen %s)\n' "$1" "$2" "$3"; tail -n 30 "$T/out" 2>/dev/null; fi
}
run() { "$@" >"$T/out" 2>&1; rc=$?; }
has() { if grep -q -- "$1" "$T/out"; then echo var; else echo yok; fi; }
newrepo() {
  mkdir -p "$1"; git -C "$1" init -q
  git -C "$1" config user.email test@example.com; git -C "$1" config user.name test
  git -C "$1" config core.autocrlf false
}
# Sahte anahtar calisma aninda uretilir; depoda gizli bilgiye benzer metin durmaz.
secret="ghp_$(head -c 4000 /dev/urandom | LC_ALL=C tr -dc 'A-Za-z0-9' | cut -c1-36)"

run "$ROOT/oneshot" verify; check "kurulu araclar degismemis" 0 $rc

run "$ROOT/bin/opengrep$EXE" test --config "$ROOT/rules" "$ROOT/tests/rules"; check "kod kurallari" 0 $rc
want="$(grep -rho 'ruleid:' "$ROOT/tests/rules" | wc -l | tr -d ' ')"
got="$("$ROOT/bin/opengrep$EXE" scan --quiet --json --config "$ROOT/rules" "$ROOT/tests/rules" | grep -o '"check_id"' | wc -l | tr -d ' ')"
check "kurallar $want hatanin hepsini buluyor" "$want" "$got"

newrepo "$T/temiz"; printf 'print("merhaba")\n' > "$T/temiz/a.py"
git -C "$T/temiz" add -A; git -C "$T/temiz" commit -qm ilk
run "$ROOT/oneshot" scan "$T/temiz"; check "temiz proje 0 doner" 0 $rc
mkdir "$T/temiz/.oneshot"
printf '{"name":"t","version":"1.0.0","lockfileVersion":3,"packages":{"":{"name":"t","version":"1.0.0"},"node_modules/lodash":{"version":"4.17.15"}}}\n' > "$T/temiz/.oneshot/package-lock.json"
run "$ROOT/oneshot" scan "$T/temiz"; check "baska klasorden taramada .oneshot atlanir" 0 $rc
rm -r "$T/temiz/.oneshot"

newrepo "$T/kotu"
cp "$ROOT/tests/rules/python.py" "$T/kotu/app.py"
cat > "$T/kotu/package-lock.json" <<'EOF'
{"name":"t","version":"1.0.0","lockfileVersion":3,"packages":{
"":{"name":"t","version":"1.0.0","dependencies":{"flatmap-stream":"0.1.1","lodash":"4.17.15"}},
"node_modules/flatmap-stream":{"version":"0.1.1"},
"node_modules/lodash":{"version":"4.17.15"}}}
EOF
printf 'token = "%s"\n' "$secret" > "$T/kotu/conf.py"
git -C "$T/kotu" add -A; git -C "$T/kotu" commit -qm ilk
rm "$T/kotu/conf.py"; git -C "$T/kotu" add -A; git -C "$T/kotu" commit -qm silindi
run "$ROOT/oneshot" scan "$T/kotu"; check "kotu proje 1 doner" 1 $rc
check "silinen anahtar git gecmisinde bulundu" var "$(has 'BULGU.*Git gecmisinde')"
check "acikli paket bulundu (lodash)" var "$(has lodash)"
check "zararli paket bulundu (flatmap-stream)" var "$(has flatmap-stream)"
check "kod hatasi bulundu" var "$(has 'BULGU.*Kod hatalari')"
check "anahtar ciktiya yazilmadi" yok "$(has "$secret")"

mkdir "$T/p"; newrepo "$T/p/proje"
mkdir "$T/p/proje/.oneshot"
( cd "$ROOT" && tar cf - --exclude=./bin --exclude=./.git . ) | ( cd "$T/p/proje/.oneshot" && tar xf - )
run "$T/p/proje/.oneshot/install.sh"; check "projeye kurulum" 0 $rc
check "proje git durumu temiz" "" "$(git -C "$T/p/proje" status --porcelain)"
run "$T/p/proje/.oneshot/install.sh"; check "ikinci kurulum da calisir" 0 $rc
printf 'x = 1\n' > "$T/p/proje/a.py"; git -C "$T/p/proje" add a.py
run git -C "$T/p/proje" commit -m temiz; check "temiz commit gecer" 0 $rc
printf 'token = "%s"\n' "$secret" > "$T/p/proje/b.py"; git -C "$T/p/proje" add b.py
run git -C "$T/p/proje" commit -m gizli; check "gizli bilgili commit durur" 1 $rc

S="$T/p/proje/.oneshot"; before="$(cat "$S/bin/SHA256SUMS")"
sed -E 's/[0-9a-f]{8}$/00000000/' "$S/tools.lock" > "$T/lock"; cp "$T/lock" "$S/tools.lock"
run "$S/install.sh"; check "ozeti tutmayan indirme reddedilir" 1 $rc
check "reddedilince eski kurulum bozulmaz" "$before" "$(cat "$S/bin/SHA256SUMS")"
printf 'x' >> "$S/bin/gitleaks$EXE"
run "$S/oneshot" verify; check "degistirilmis arac yakalanir" 1 $rc
run "$S/install.sh" --uninstall; check "kaldirma" 0 $rc
check "kanca kaldirildi" yok "$([ -e "$T/p/proje/.git/hooks/pre-commit" ] && echo var || echo yok)"

newrepo "$T/kancali"; mkdir -p "$T/kancali/.git/hooks"; printf '#!/bin/sh\n# benim\n' > "$T/kancali/.git/hooks/pre-commit"
run "$ROOT/install.sh" "$T/kancali"; check "mevcut kancaya dokunulmaz" "# benim" "$(tail -n 1 "$T/kancali/.git/hooks/pre-commit")"

newrepo "$T/ortak"; mkdir "$T/ortak-kanca"; git -C "$T/ortak" config core.hooksPath "$T/ortak-kanca"
run "$ROOT/install.sh" "$T/ortak"; check "ortak kanca klasorune yazilmaz" "" "$(ls -A "$T/ortak-kanca")"

export RESTIC_PASSWORD="test-$RANDOM$RANDOM"
run "$ROOT/oneshot" backup "$T/yedek" "$T/temiz"; check "yedek alma" 0 $rc
rm "$T/temiz/a.py"
run "$ROOT/oneshot" restore "$T/yedek" "$T/geri"; check "geri yukleme" 0 $rc
check "dosya ayni geri geldi" 'print("merhaba")' "$(cat "$T/geri/a.py" 2>/dev/null)"
run "$ROOT/oneshot" restore "$T/yedek" "$T/geri"; check "dolu klasorun uzerine yazmaz" 2 $rc
RESTIC_PASSWORD=yanlis run "$ROOT/oneshot" restore "$T/yedek" "$T/geri2"; check "yanlis parola reddedilir" 2 $rc

run sh -c "printf 'password123\n' | '$ROOT/oneshot' password"; check "sizmis parola yakalanir" 1 $rc
run "$ROOT/oneshot" web http://example.com; check "sifresiz adres reddedilir" 2 $rc
run "$ROOT/oneshot" web https://github.com; check "web denetimi HSTS goruyor" var "$(has 'OK.*HSTS')"
check "web denetimi DMARC goruyor" var "$(has 'OK.*DMARC')"

printf '\n%s gecti, %s kaldi\n' "$pass" "$fail"
[ "$fail" = 0 ]
