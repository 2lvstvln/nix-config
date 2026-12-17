let
  # reuses the catppuccin-mocha slot names so neovim and vscodium need no per-plugin overrides
  ash = {
    rosewater = "#c9b8b8";
    flamingo = "#c4a9a9";
    pink = "#dfe6ee";
    mauve = "#a8c0d6";
    red = "#c27a7a";
    maroon = "#b38888";
    peach = "#c8a27a";
    yellow = "#c4b28a";
    green = "#8fa88f";
    teal = "#86a8a6";
    sky = "#8fb0b8";
    sapphire = "#8aa6b8";
    blue = "#8a9bb4";
    lavender = "#a3a8c9";
    text = "#d4d4da";
    subtext1 = "#b8b8c2";
    subtext0 = "#a0a0aa";
    overlay2 = "#8e8e99";
    overlay1 = "#74747e";
    overlay0 = "#5c5c66";
    surface2 = "#3a3a42";
    surface1 = "#2a2a31";
    surface0 = "#1a1a1f";
    base = "#0c0c0f";
    mantle = "#09090b";
    crust = "#060608";
  };
in
{
  inherit ash;

  ui = {
    inherit (ash)
      base
      text
      green
      red
      yellow
      ;
    surface = ash.surface1;
    bright = ash.pink;
    accent = ash.mauve;
    mute = ash.overlay2;
    dim = ash.overlay0;
    param = "#b4b4bd";
    ghost = "#4a4a54";
  };

  ansi = [
    ash.surface0
    ash.red
    ash.green
    ash.yellow
    ash.blue
    ash.lavender
    ash.teal
    ash.subtext0
    ash.overlay0
    "#d08c8c"
    "#a3bba3"
    "#d1c29f"
    "#9fb0c8"
    "#b8bcd8"
    "#9bbcba"
    ash.text
  ];

  opacity = {
    active = 0.85;
    inactive = 0.72;
    terminal = 0.72;
  };
}
