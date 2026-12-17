{ pkgs, theme, ... }:
let
  animations = pkgs.writeText "picom-animations.conf" ''
    animations = (
      { triggers = [ "open", "show" ]; preset = "appear"; duration = 0.15; scale = 0.95; },
      { triggers = [ "close", "hide" ]; preset = "disappear"; duration = 0.1; scale = 0.95; }
    );
  '';

  # the nixos module can't write a list of groups, so add it to the generated config here
  # $2 is the config path from "--config <path>"
  picom = pkgs.writeShellScriptBin "picom" ''
    conf=$XDG_RUNTIME_DIR/picom.conf
    ${pkgs.coreutils}/bin/cat "$2" ${animations} >"$conf"
    exec ${pkgs.picom}/bin/picom --config "$conf"
  '';
in
{
  services.picom = {
    enable = true;
    package = picom;
    backend = "glx";
    vSync = true;

    fade = true;
    fadeDelta = 4;
    fadeSteps = [
      0.08
      0.08
    ];
    shadow = false;

    activeOpacity = theme.opacity.active;
    inactiveOpacity = theme.opacity.inactive;

    opacityRules = [
      # fullscreen windows must stay opaque, or picom never unredirects them
      "100:fullscreen"
      "90:class_g = 'org.vinegarhq.Sober' && !fullscreen"
      "90:class_g = 'Sober' && !fullscreen"
      "90:name *= 'Sober' && !fullscreen"
      "100:class_g = 'firefox'"
      "100:class_g = 'Firefox'"
      # dunst never takes focus, so it would get the inactive opacity
      "100:class_g = 'Dunst'"
      # see-through video and screenshots look bad and cost gpu for the blur
      "100:class_g = 'mpv'"
      "100:class_g = 'flameshot'"
      "100:class_g = 'obs'"
    ];

    settings = {
      blur = {
        method = "dual_kawase";
        # blur is the biggest gpu cost on the 2 cu radeon 610m, 5 is the cheapest that still looks smooth
        strength = 5;
      };

      blur-background-exclude = [ "window_type = 'dock'" ];

      corner-radius = 12;
      rounded-corners-exclude = [ "window_type = 'dock'" ];

      unredir-if-possible = true;
      use-damage = true;
      detect-client-opacity = true;
    };
  };
}
