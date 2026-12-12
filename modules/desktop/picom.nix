{ ... }:
{
  services.picom = {
    enable = true;
    backend = "glx";
    vSync = true;

    fade = true;
    fadeDelta = 4;
    shadow = false;

    activeOpacity = 0.85;
    inactiveOpacity = 0.72;

    # first matching rule wins
    opacityRules = [
      # fullscreen windows must stay opaque, or picom never unredirects them
      "100:fullscreen"
      "90:class_g = 'org.vinegarhq.Sober' && !fullscreen"
      "90:class_g = 'Sober' && !fullscreen"
      "90:name *= 'Sober' && !fullscreen"
      # firefox stays opaque, userchrome makes only the toolbars translucent
      "100:class_g = 'firefox'"
      "100:class_g = 'Firefox'"
      # dunst never takes focus, so it would get the inactive opacity
      # dunst sets its own background alpha
      "100:class_g = 'Dunst'"
    ];

    settings = {
      blur = {
        method = "dual_kawase";
        strength = 7;
      };

      corner-radius = 12;
      rounded-corners-exclude = [ "window_type = 'dock'" ];

      unredir-if-possible = true;
    };
  };
}
