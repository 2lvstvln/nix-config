{ pkgs }:
pkgs.writeShellScript "dwm-status" ''
  pidfile=$XDG_RUNTIME_DIR/dwm-status.pid
  echo $$ >"$pidfile"
  trap 'rm -f "$pidfile"' EXIT

  # usr1 means "redraw now": cut the nap short and skip the next one
  trap 'poke=1; kill $nap 2>/dev/null' USR1

  while true; do
    poke=

    vol=$(${pkgs.wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    case $vol in
      *MUTED*) vol="mute" ;;
      "Volume: "*) vol=''${vol#Volume: }; vol="$((10#''${vol/./}))%" ;;
      *) vol="-" ;;
    esac

    bat=""
    for b in /sys/class/power_supply/BAT*; do
      [ -r "$b/capacity" ] || continue
      bat="  bat $(<"$b/capacity")%"
      [ "$(<"$b/status")" = Charging ] && bat="$bat+"
      break
    done

    printf -v now '%(%a %d %b  %H:%M)T' -1
    ${pkgs.xsetroot}/bin/xsetroot -name " vol $vol$bat  $now "

    # wake up at the next minute so the clock stays exact, but no later than 15s for volume and battery
    if [ -z "$poke" ]; then
      printf -v sec '%(%S)T' -1
      left=$((60 - 10#$sec))
      ${pkgs.coreutils}/bin/sleep $((left > 15 ? 15 : left)) &
      nap=$!
      wait $nap
    fi
  done
''
