{ ... }:
{
  imports = [
    ./dwm
    ./picom.nix
    ./sddm.nix
    ./fonts.nix
    ./files.nix
    ./apps.nix
    ./roblox.nix
  ];

  services.xserver.enable = true;
  hardware.graphics.enable = true;
}
