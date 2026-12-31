# brainfuck rice, user side. system side: modules/desktop/brainfuck.nix
{ ... }:
{
  xdg.configFile = {
    "quickshell/brainfuck".source = ./quickshell;
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/hyprlock.conf".source = ./hypr/hyprlock.conf;
    "hypr/hypridle.conf".source = ./hypr/hypridle.conf;
  };
}
