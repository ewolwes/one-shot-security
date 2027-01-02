# shellcheck shell=bash
# Sifreli yedek (restic).

cmd_backup() {
  local dest="${1:-$BACKUP_TARGET}" dir="${2:-.}" r rc
  [ -n "$dest" ] || { usage backup; exit 2; }
  [ -d "$dir" ] || die "$(T "Klasor yok" "No such folder"): $dir"
  r="$(tool restic)" || exit 2
  [ -n "${RESTIC_PASSWORD:-}${RESTIC_PASSWORD_FILE:-}" ] ||
    T "Yedek parolasi sorulacak. Kaybederseniz yedek acilamaz." "You will be asked for the backup password. If you lose it, the backup cannot be opened."
  "$r" -r "$dest" cat config >/dev/null; rc=$?
  case $rc in
    0) ;;
    10) "$r" -r "$dest" init || die "$(T "Yedek hedefi hazirlanamadi" "Could not prepare the target")" ;;
    *) die "$(T "Yedek hedefi acilamadi (parola veya erisim)" "Could not open the target (password or access)")" ;;
  esac
  ( cd "$dir" && "$r" -r "$dest" backup --exclude .oneshot . ) || die "$(T "Yedek alinamadi" "Backup failed")"
  "$r" -r "$dest" check || die "$(T "Yedek dogrulanamadi" "Backup verification failed")"
  T "Yedek alindi ve dogrulandi. Bir kopyayi bagli olmayan diskte tutun." "Backup made and verified. Keep one copy on a disconnected disk."
}

cmd_restore() {
  local r
  [ $# -eq 2 ] || { usage restore; exit 2; }
  if [ -e "$2" ] && [ -n "$(ls -A "$2" 2>/dev/null)" ]; then die "$(T "Klasor bos degil, uzerine yazilmaz" "The folder is not empty"): $2"; fi
  r="$(tool restic)" || exit 2
  "$r" -r "$1" restore latest --target "$2" || die "$(T "Geri yuklenemedi" "Restore failed")"
}
