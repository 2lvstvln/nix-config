{ vars, ... }:
{
  imports = [
    ./terminal/alacritty.nix
    ./apps/qbittorrent.nix
    ./apps/nautilus.nix
    ./apps/mpv.nix
    ./desktop/rofi.nix
    ./desktop/brainfuck
    ./notifications/dunst.nix
    ./browser/zen
    ./editor/neovim
    ./editor/vscodium.nix
    ./editor/format.nix
    ./git.nix
    ./appearance.nix
    ./notes/obsidian.nix
  ];

  home = {
    inherit (vars) username;
    homeDirectory = vars.home;
    stateVersion = "26.11";
  };

  manual = {
    manpages.enable = false;
    html.enable = false;
    json.enable = false;
  };
}
