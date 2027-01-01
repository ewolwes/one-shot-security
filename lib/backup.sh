# shellcheck shell=bash
# Sifreli yedek (restic).

cmd_backup() {
  local dest="${1:-$BACKUP_TARGET}" dir="${2:-.}" r rc
  [ -n "$dest" ] || { usage backup; exit 2; }
  [ -d "$dir" ] || die "$(T "klasor yok" "no such folder"): $dir"
  r="$(tool restic)" || exit 2
  [ -n "${RESTIC_PASSWORD:-}${RESTIC_PASSWORD_FILE:-}" ] ||
    T "Yedek parolasi sorulacak. Kaybederseniz yedek acilamaz." "You will be asked for the backup password. If you lose it, the backup cannot be opened."
  "$r" -r "$dest" cat config >/dev/null; rc=$?
  case $rc in
    0) ;;
    10) "$r" -r "$dest" init || die "$(T "yedek hedefi hazirlanamadi" "could not prepare the target")" ;;
    *) die "$(T "yedek hedefi acilamadi (parola veya erisim)" "could not open the target (password or access)")" ;;
  esac
  ( cd "$dir" && "$r" -r "$dest" backup --exclude .oneshot . ) || die "$(T "yedek alinamadi" "backup failed")"
  "$r" -r "$dest" check || die "$(T "yedek dogrulanamadi" "backup verification failed")"
  T "Yedek alindi ve dogrulandi. Bir kopyayi bagli olmayan diskte tutun." "Backup made and verified. Keep one copy on a disconnected disk."
}

cmd_restore() {
  local r
  [ $# -eq 2 ] || { usage restore; exit 2; }
  if [ -e "$2" ] && [ -n "$(ls -A "$2" 2>/dev/null)" ]; then die "$(T "klasor bos degil, uzerine yazilmaz" "the folder is not empty"): $2"; fi
  r="$(tool restic)" || exit 2
  "$r" -r "$1" restore latest --target "$2" || die "$(T "geri yuklenemedi" "restore failed")"
}
