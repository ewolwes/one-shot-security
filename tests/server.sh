#!/usr/bin/env bash
# Sunucu denetimini ve ag gecidi uyarisini tek kullanimlik kapsayicida dener. Kullanim: tests/server.sh debian:13
# shellcheck disable=SC2016,SC2154
set -uo pipefail
rc=0
# shellcheck source=/dev/null
. "$(dirname "$0")/helper.sh"
IMG="${1:?imaj adi}"; N="oss-srv-$$"
trap 'docker rm -f "$N" >/dev/null 2>&1; docker rmi "$N" >/dev/null 2>&1; rm -rf "$T"' EXIT
docker build -q -t "$N" - >/dev/null <<EOF || exit 1
FROM $IMG
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y -qq openssh-server sudo iproute2 nftables cron python3 curl ca-certificates >/dev/null
RUN ssh-keygen -A && mkdir -p /run/sshd
EOF
docker run -d --name "$N" --cap-add NET_ADMIN "$N" sleep 3600 >/dev/null || exit 1
copy_kit "$T/kit"; docker exec "$N" mkdir /opt/.oneshot; docker cp -q "$T/kit/." "$N:/opt/.oneshot"
srv() { docker exec -e ONESHOT_LANG=tr "$N" "$@"; }
sh_() { srv bash -c "$1"; }
K=/opt/.oneshot/oneshot

# --- zayif sunucu: her eksik bulunmali
sh_ 'printf "PasswordAuthentication yes\nPermitRootLogin yes\nPort 1988\n" > /etc/ssh/sshd_config.d/00-test.conf
  useradd -m ali; echo "gizli:x:0:0::/root:/bin/sh" >> /etc/passwd; echo "bos::20000::::::" >> /etc/shadow
  mkdir -p /home/ali/.ssh; echo "ssh-ed25519 AAAA ali@laptop" > /home/ali/.ssh/authorized_keys
  echo "* * * * * root true" > /etc/cron.d/yeni-gorev'
docker exec -d "$N" python3 -m http.server 6379 --bind 0.0.0.0
docker exec -d "$N" python3 -m http.server 5432 --bind 127.0.0.1
sleep 2
before="$(sh_ 'find /etc -type f -exec sha256sum {} + | sort | sha256sum')"
run srv "$K" server; check "zayif sunucu 1 doner" 1 "$rc"
for a in 'EKSIK.*Parolayla giris acik' 'EKSIK.*Root parolayla girebilir' 'EKSIK.*guvenlik duvari yok' 'EKSIK.*acik port: 6379 (python3)' \
  'EKSIK.*guncellemeleri otomatik degil' 'EKSIK.*Root yetkili baska hesap: gizli' 'EKSIK.*Parolasi bos hesap: bos' 'BILGI.*ali (ali@laptop)' 'BILGI.*yeni-gorev' \
  'OK.*SSH, PAM ve sudo' 'OK.*ld.so.preload'; do check "bulundu: $a" var "$(has "$a")"; done
check "yalniz ic agda dinleyen port sayilmaz" yok "$(has 5432)"
check "denetim /etc altinda bir sey degistirmez" "$before" "$(sh_ 'find /etc -type f -exec sha256sum {} + | sort | sha256sum')"

# --- ayarlar: izinli port, kapatilan bolum, zamanlama
run srv env SERVER_PORTS=6379 SERVER_SKIP=updates "$K" server
check "izin verilen port eksik sayilmaz" "yok var" "$(has 'acik port: 6379') $(has 'OK.*izin verdikleriniz: 6379')"
check "kapatilan bolume bakilmaz" "var yok" "$(has 'bakilmadi: updates') $(has '== Guncelleme')"
gorev() { sh_ "crontab -l 2>/dev/null | grep 'one-shot-server' | cut -d' ' -f1-5 | paste -sd'|' -"; }
run srv "$K" server on; check "zamanlama acilir" "0 0 7 * * *" "$rc $(gorev)"
run srv env SERVER_SCHEDULE=weekly SERVER_TIME=08:09 "$K" server on; check "zaman degisir, tek gorev kalir" "0 9 8 * * 1" "$rc $(gorev)"
run srv "$K" server status; check "durum zamani ve son denetimi gosterir" "var var" "$(has 'Pazartesi 08:09') $(has 'Son denetim')"
run srv env GATEWAY_MINUTES=15 "$K" gateway on; check "gecit suresi ayarlanir" "0 1" "$rc $(sh_ "crontab -l | grep -cF '*/15 * * * *'")"
run srv "$K" gateway off
run srv /opt/.oneshot/install.sh --yes --without opengrep,gitleaks,osv-scanner,restic; check "kurulum zamanlamayi korur" "0 9 8 * * 1" "$rc $(gorev)"
run srv "$K" server off; check "zamanlama kapanir" "0 " "$rc $(gorev)"
run srv "$K" server on; run srv /opt/.oneshot/install.sh --uninstall; check "kaldirma gorevi siler" "0 " "$rc $(gorev)"
sh_ 'useradd -m yetkisiz; chmod -R a+rX /opt/.oneshot'
run docker exec -u yetkisiz "$N" "$K" server on; check "yetkisi olmayan zamanlayamaz" 2 "$rc"

# --- parola calan degisiklikler
sh_ 'cp /usr/sbin/sshd /root/sshd.asil; printf x >> /usr/sbin/sshd; echo /tmp/a.so > /root/preload; cp /root/preload /etc/ld.so.preload
  echo "auth optional pam_exec.so expose_authtok /tmp/cal" >> /etc/pam.d/common-auth' 2>/dev/null
run srv "$K" server
check "degistirilmis sshd, preload ve PAM yakalanir" "var var var" "$(has 'EKSIK.*/usr/sbin/sshd') $(has 'EKSIK.*ld.so.preload') $(has 'EKSIK.*pam.d/common-auth')"

# --- duzeltilmis sunucu
sh_ 'rm /etc/ld.so.preload; cp /root/sshd.asil /usr/sbin/sshd; sed -i /pam_exec/d /etc/pam.d/common-auth; sed -i /^gizli:/d /etc/passwd; sed -i /^bos:/d /etc/shadow; pkill -x python3
  printf "PasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin prohibit-password\nPort 1988\n" > /etc/ssh/sshd_config.d/00-test.conf
  nft add table inet f; nft "add chain inet f input { type filter hook input priority 0; policy drop; }"; nft add rule inet f input ct state established,related accept; nft add rule inet f input iif lo accept' 2>/dev/null
run srv "$K" server
check "duzeltilenler tamam gorunur" "var var var var var" "$(has 'OK.*Yalniz anahtarla') $(has 'OK.*Root parolayla giremez') $(has 'OK.*Guvenlik duvari gelen') $(has 'OK.*yalniz web ve SSH') $(has 'OK.*SSH, PAM ve sudo')"
sh_ 'nft flush ruleset; mv "$(command -v ss)" /root/ss.asil'
run srv "$K" server; check "port listesi okunamazsa tamam demez" "var yok" "$(has 'EKSIK.*portlar okunamadi') $(has 'OK.*yalniz web ve SSH')"

# --- ag gecidi
run srv "$K" gateway on; check "gecit izleme acilir" "0 1" "$rc $(sh_ "crontab -l | grep -c 'gateway check'")"
run srv "$K" gateway on; check "iki kez acmak tek gorev birakir" 1 "$(sh_ "crontab -l | grep -c 'gateway check'")"
run srv "$K" gateway check; check "degisiklik yoksa sessiz" "0 0" "$rc $(wc -c < "$T/out" | tr -d ' ')"
sh_ 'g=$(ip -4 route show default | awk "{print \$3}"); ip neigh replace "$g" lladdr 02:00:00:00:00:66 dev eth0 nud permanent'
run srv "$K" gateway check; check "gecidin adresi degisince uyarir" "1 var" "$rc $(has 'UYARI.*02:00:00:00:00:66')"
run srv "$K" gateway check; check "ayni degisiklik bir kez bildirilir" 0 "$rc"
run srv "$K" gateway status; check "degisiklik durumda gorunur" var "$(has '-> 02:00:00:00:00:66')"
run srv "$K" server; check "denetim son degisikligi gosterir" "var var" "$(has 'OK.*Ag gecidi izleniyor') $(has 'BILGI.*02:00:00:00:00:66')"
run srv "$K" gateway off; check "gecit izleme kapanir" "0 0" "$rc $(sh_ "crontab -l | grep -c 'gateway check'")"
finish "$IMG: "
