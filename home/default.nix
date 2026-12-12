{ username, ... }:
{
  imports = [
    ./terminal/kitty.nix
    ./notifications/dunst.nix
    ./browser/firefox
    ./editor/neovim
    ./editor/vscodium.nix
    ./editor/format.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
