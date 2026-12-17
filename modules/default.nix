{ ... }:
{
  imports = [
    ./system/boot.nix
    ./system/nix.nix
    ./system/performance.nix
    ./system/users.nix
    ./system/audio.nix
    ./system/virtualisation.nix

    ./desktop/xorg.nix
    ./desktop/dwm
    ./desktop/picom.nix
    ./desktop/sddm.nix
    ./desktop/fonts.nix
    ./desktop/files.nix
    ./desktop/apps.nix
    ./desktop/games.nix

    ./shell
    ./dev
  ];
}
