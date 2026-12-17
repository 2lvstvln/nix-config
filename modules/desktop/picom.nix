{ theme, ... }:
{
  services.picom = {
    enable = true;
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
