# shellcheck shell=bash
# Surum gecisi ve zamanlanmis guncelleme.

kit_git() { git -C "$HERE" -c core.hooksPath=/dev/null -c advice.detachedHead=false "$@"; }
# Kapsayici ayar dosyalarini okuyabilsin diye git dosyalari normal izinle yazar.
kit_checkout() { ( umask 022; kit_git checkout -q --force "$1" ); }
newest() { sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1; }

cmd_update() {
  local yes=0 cur new old tools=0 shield=0 answer failed=""
  # Zamanlanmis gorevlerde PATH kisadir.
  PATH="$PATH:/usr/local/bin:/opt/homebrew/bin"
  case "${1:-}" in ""|--check) ;; --yes) yes=1 ;; *) usage update; exit 2 ;; esac
  [ -e "$HERE/.git" ] || die "$(T "Bu kopya git ile indirilmemis" "This copy was not downloaded with git")"
  cur="$(cat "$HERE/VERSION")"
  new="$(kit_git ls-remote --tags origin 'v*' | sed -nE 's#.*refs/tags/v([0-9]+\.[0-9]+\.[0-9]+)$#\1#p' | newest)"
  [ -n "$new" ] || die "$(T "Surum listesi alinamadi" "Could not read the version list")"
  if [ "$(printf '%s\n%s\n' "$cur" "$new" | newest)" = "$cur" ]; then say "$(T Guncel "Up to date"): $cur"; return 0; fi
  say "$(T "Yeni surum" "New version"): $cur -> $new"
  [ "${1:-}" != --check ] || return 1
  [ -z "$(kit_git status --porcelain --untracked-files=no)" ] ||
    die "$(T "Paketin kendi dosyalari degistirilmis; ustune yazilmadi" "Files of the kit were edited; nothing was overwritten"): git -C \"$HERE\" status"
  if [ "$yes" = 0 ]; then
    [ -t 0 ] || die "$(T "Onay icin" "To approve"): oneshot update --yes"
    printf '%s ' "$(T "Guncellensin mi? [e/H]" "Update now? [y/N]")"; read -r answer
    case "$answer" in e|E|y|Y) ;; *) return 0 ;; esac
  fi
  if has_component shield && command -v docker >/dev/null 2>&1 && [ -n "$(shield_compose ps -q 2>/dev/null)" ]; then shield=1; fi

  old="$(kit_git rev-parse HEAD)"
  kit_git fetch -q --depth 1 origin "refs/tags/v$new:refs/tags/v$new" || die "$(T "Yeni surum indirilemedi" "Download failed")"
  if ! kit_git diff --quiet HEAD "v$new" -- tools.lock && [ -d "$BIN" ]; then
    tools=1; rm -rf "$HERE/.bin-old"; cp -R "$BIN" "$HERE/.bin-old" || die "$(T "Yer yok" "No space")"
  fi
  kit_checkout "v$new" || failed="git checkout"
  if [ -z "$failed" ] && [ "$tools" = 1 ]; then bash "$HERE/install.sh" --tools-only || failed="$(T "Araclar kurulamadi" "Tools could not be installed")"; fi
  if [ -z "$failed" ] && [ "$shield" = 1 ]; then
    { bash "$HERE/oneshot" shield restart && bash "$HERE/oneshot" shield test; } || failed="$(T "Kalkan yeni surumle calismadi" "The shield did not work with the new version")"
  fi
  if [ -n "$failed" ]; then
    say "$(T "GERI ALINIYOR" "ROLLING BACK"): $failed"
    kit_checkout "$old" || die "git -C \"$HERE\" checkout $old"
    if [ "$tools" = 1 ]; then rm -rf "$BIN"; mv "$HERE/.bin-old" "$BIN"; fi
    [ "$shield" = 0 ] || bash "$HERE/oneshot" shield restart || die "$(T "Kalkan eski surumle de baslamadi" "The shield did not start with the old version either")"
    die "$(T "Guncelleme yapilmadi, devam eden surum" "Not updated, still on"): $cur"
  fi
  rm -rf "$HERE/.bin-old"
  say "$(T Guncellendi Updated): $new"
  if has_component fail2ban && ! kit_git diff --quiet "$old" HEAD -- monitor/fail2ban; then
    T "Fail2ban kurallari yenilendi. Uygulamak icin: oneshot fail2ban on" "New fail2ban rules. To apply them: oneshot fail2ban on"
  fi
}

# Her gece bir kez "update --yes" calistiran gorev. Varsayilan olarak kapalidir.
cmd_autoupdate() {
  local id="one-shot-security $HERE" name hour="$((RANDOM % 4 + 2))" minute="$((RANDOM % 60))" state=1
  case "${1:-}" in on|off|status) ;; *) usage autoupdate; exit 2 ;; esac
  if [ -n "$EXE" ]; then
    name="OneShotSecurity-$(printf '%s' "$HERE" | cksum | cut -d' ' -f1)"
    export MSYS2_ARG_CONV_EXCL='*'
    case "$1" in
      on) schtasks /Create /F /SC DAILY /ST "$(printf '%02d:%02d' "$hour" "$minute")" /TN "$name" \
            /TR "\"$(MSYS2_ARG_CONV_EXCL='' cygpath -w "$HERE/oneshot.cmd")\" update --yes" >/dev/null || die schtasks ;;
      off) schtasks /Delete /F /TN "$name" >/dev/null 2>&1 ;;
    esac
    schtasks /Query /TN "$name" >/dev/null 2>&1 || state=0
  else
    command -v crontab >/dev/null 2>&1 || die "$(T "Crontab yok. Kendi zamanlayiciniza ekleyin" "No crontab. Add this to your scheduler"): \"$HERE/oneshot\" update --yes"
    case "$HERE" in *[\'%]*) die "$(T "Klasor yolunda ' veya % olmamali" "The folder path must not contain ' or %")" ;; esac
    if [ "$1" != status ]; then
      { crontab -l 2>/dev/null | grep -vF "# $id"
        [ "$1" = off ] || printf "%s\n" "$minute $hour * * * '$HERE/oneshot' update --yes >/dev/null 2>&1 # $id"
      } | crontab - || die crontab
    fi
    [[ "$(crontab -l 2>/dev/null)" == *"# $id"* ]] || state=0
  fi
  case "$1" in on) add_component autoupdate; settings_save ;; off) drop_component autoupdate; settings_save ;; esac
  if [ "$state" = 1 ]; then T "Otomatik guncelleme acik" "Automatic updates are on"
  else T "Otomatik guncelleme kapali" "Automatic updates are off"; fi
  [ "$1" != on ] || [ "$state" = 1 ]
}
