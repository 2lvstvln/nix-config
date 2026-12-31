{
  pkgs,
  vars,
  theme,
  ...
}:
let
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  # the volume keys poke the status script so the bar redraws at once instead of on its next tick
  pokeBar = "kill -USR1 $(cat $XDG_RUNTIME_DIR/dwm-status.pid) 2>/dev/null";

  # prepended to config.h so theme.nix stays the only place colors are defined
  prelude = with theme.ui; ''
    static const char col_base[] = "${base}";
    static const char col_surface[] = "${surface}";
    static const char col_text[] = "${text}";
    static const char col_accent[] = "${accent}";

    #define VOLUME_UP "${wpctl} set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+; ${pokeBar}"
    #define VOLUME_DOWN "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-; ${pokeBar}"
    #define VOLUME_MUTE "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle; ${pokeBar}"
  '';

  status = import ./status.nix { inherit pkgs; };
in
{
  services.displayManager.defaultSession = "none+dwm";

  services.xserver = {
    windowManager.dwm = {
      enable = true;
      package = pkgs.dwm.override { conf = prelude + builtins.readFile ./config.h; };
    };

    displayManager.sessionCommands = ''
      for f in ${vars.wallpaper}.jpg ${vars.wallpaper}.png; do
        if [ -f "$f" ]; then
          ${pkgs.feh}/bin/feh --no-fehbg --bg-fill "$f" &
          break
        fi
      done

      ${status} &
      ${pkgs.alacritty}/bin/alacritty --daemon &
    '';
  };

  # the udev rule lets the video group change brightness without root
  environment.systemPackages = [ pkgs.brightnessctl ];
  services.udev.packages = [ pkgs.brightnessctl ];
}
