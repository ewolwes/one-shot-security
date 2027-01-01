#!/usr/bin/env bash
# fail2ban'i tek kullanimlik kapsayicilarda dener: sunucu, saldirgan, masum ve izinli istemci.
# Bu makinenin SSH ve guvenlik duvarina dokunmaz. Kullanim: tests/fail2ban.sh debian:13
# shellcheck disable=SC2086,SC2154
set -uo pipefail
rc=0
# shellcheck source=/dev/null
. "$(dirname "$0")/helper.sh"
IMG="${1:?imaj adi}"; N="oss-f2b-$$"
trap 'docker rm -f "$N-sunucu" "$N-saldirgan" "$N-masum" "$N-izinli" >/dev/null 2>&1; docker network rm "$N" >/dev/null 2>&1; docker rmi "$N" >/dev/null 2>&1; rm -rf "$T"' EXIT

docker build -q -t "$N" - >/dev/null <<EOF || exit 1
FROM $IMG
ENV container=docker DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y -qq systemd systemd-sysv dbus openssh-server openssh-client python3 procps git curl bzip2 ca-certificates >/dev/null
RUN ssh-keygen -A && sed -i 's/^#*Port .*/Port 1988/' /etc/ssh/sshd_config && systemctl enable ssh
STOPSIGNAL SIGRTMIN+3
CMD ["/lib/systemd/systemd"]
EOF
docker network create "$N" >/dev/null || exit 1
docker run -d --name "$N-sunucu" --network "$N" --privileged --tmpfs /run --tmpfs /run/lock "$N" >/dev/null || exit 1
for k in saldirgan masum izinli; do docker run -d --name "$N-$k" --network "$N" "$N" sleep 3600 >/dev/null || exit 1; done
ip() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$N-$1"; }
S="$(ip sunucu)"; M="$(ip masum)"; I="$(ip izinli)"; X="$(ip saldirgan)"
srv() { docker exec "$N-sunucu" "$@"; }
for _ in $(seq 1 60); do srv systemctl is-active -q ssh && break; sleep 1; done
# Ubuntu'da SSH portunu ssh.socket dinler; ayardaki portu almasi icin yenilenir.
srv systemctl daemon-reload; srv sh -c 'systemctl restart ssh.socket 2>/dev/null; systemctl restart ssh'

ulasir() { [[ "$(docker exec "$N-$1" timeout 5 bash -c "exec 3<>/dev/tcp/$S/1988 && head -c 4 <&3" 2>/dev/null)" == SSH-* ]] && echo evet || echo hayir; }
dene() { # istemci kullanici kac
  for _ in $(seq 1 "$3"); do
    # Yasak baglanti acikken gelirse ssh dakikalarca asili kalir; o sirada yasak da dolar.
    docker exec "$N-$1" timeout 10 ssh -p 1988 -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$2@$S" true >/dev/null 2>&1; done; }
yasakli() { [[ " $(srv fail2ban-client status "$1" 2>/dev/null | tr '\n\t' '  ') " == *" $2 "* ]] && echo evet || echo hayir; }
bekle() { for _ in $(seq 1 20); do [ "$(yasakli "$1" "$2")" = evet ] && break; sleep 1; done; yasakli "$1" "$2"; }

check "basta herkes ulasir" "evet evet evet" "$(ulasir saldirgan) $(ulasir masum) $(ulasir izinli)"
copy_kit "$T/kit"; srv mkdir /opt/.oneshot; docker cp -q "$T/kit/." "$N-sunucu:/opt/.oneshot"
K=/opt/.oneshot/oneshot
run srv "$K" fail2ban on "x;id"; check "bozuk adres reddedilir" 2 $rc
# Tek komutla her sey, standart 5 yerine 3 deneme. Kalkan kaydi sahte dosyadan okunur.
run docker exec -e "SSH_CONNECTION=$I 50000 $S 1988" -e F2B_MAXRETRY=3 -e F2B_WEB=yes -e SHIELD_BACKEND=http://app:3000 "$N-sunucu" /opt/.oneshot/install.sh --yes --with fail2ban
check "tek komutla sunucu kurulumu" 0 $rc
run srv "$K" fail2ban test; check "yasak guvenlik duvarina ulasiyor (ssh ve web)" "0 var var" "$rc $(has 'OK.*sshd') $(has 'OK.*oneshot-web')"
check "SSH portu, deneme sayisi ve bagli yonetici" "1 1 1" "$(for a in '^port = 1988$' '^maxretry = 3$' "^ignoreip = .* $I\$"; do srv grep -c "$a" /etc/fail2ban/jail.d/oneshot-ssh.local; done | paste -sd' ' -)"

# CVE-2026-109786: saldirgan, masumun adresini kullanici adina yazar.
dene saldirgan "x $M on" 5
check "saldirgan yasaklandi" evet "$(bekle sshd "$X")"
check "yasak gunluge yazildi" 1 "$(srv grep -cF "[sshd] Ban $X" /var/log/fail2ban.log)"
check "masum yasaklanmadi (CVE-2026-109786)" "hayir evet" "$(yasakli sshd "$M") $(ulasir masum)"
check "saldirgan ulasamaz" hayir "$(ulasir saldirgan)"
dene izinli yok 6; sleep 4; check "izinli adres yasaklanmaz" evet "$(ulasir izinli)"
run srv "$K" fail2ban unban "$X"; check "yasak kaldirma" "0 evet" "$rc $(ulasir saldirgan)"

# Kalkana tekrar tekrar takilan adres; istegin icine yazilan sahte satir baskasini yasaklatamaz.
srv bash -c 'for i in $(seq 1 12); do printf "%s [error] 12#12: *%s [client 198.51.100.20] ModSecurity: Access denied with code 403 (phase 2). uri: /?a=[client 198.51.100.66] ModSecurity: Access denied with code 403\n" "$(date -u "+%Y/%m/%d %H:%M:%S")" "$i"; done >> /opt/.oneshot/monitor/logs/shield/error.log'
check "web saldirgani yasaklandi" evet "$(bekle oneshot-web 198.51.100.20)"
check "sahte satirdaki adres yasaklanmadi" hayir "$(yasakli oneshot-web 198.51.100.66)"
run srv "$K" logs report; check "rapor yasaklari gosterir" "var var" "$(has "$X (sshd)") $(has '198.51.100.20 (oneshot-web)')"

run srv "$K" fail2ban on; check "ikinci kez acmak izinli adresi korur" "0 1" "$rc $(srv grep -c "^ignoreip = .* $I\$" /etc/fail2ban/jail.d/oneshot-ssh.local)"
srv systemctl restart fail2ban; sleep 5
run srv "$K" fail2ban test; check "yeniden baslayinca calisir" "0 enabled" "$rc $(srv systemctl is-enabled fail2ban 2>/dev/null)"
run srv /opt/.oneshot/install.sh --uninstall; check "kaldirma iz birakmaz" "0 0" "$rc $(srv sh -c 'ls /etc/fail2ban/*/oneshot-* /etc/fail2ban/filter.d/sshd.local 2>/dev/null | wc -l' | tr -d ' ')"
[ "$fail" = 0 ] || srv sh -c 'tail -n 40 /var/log/fail2ban.log; journalctl -u ssh -n 20 --no-pager'
finish "$IMG: "
