{ pkgs, ... }:
{
  environment.systemPackages =
    (with pkgs.kdePackages; [
      dolphin
      kio-extras
      kio-fuse
      breeze-icons
    ])
    ++ [
      pkgs.nautilus
      pkgs.libmtp
    ];

  services.udev.packages = [ pkgs.libmtp ];
  services.udisks2.enable = true;
  services.gvfs.enable = true;
}
