{
  pkgs,
  lib,
  vars,
  ...
}:
let
  avatar = ../../assets/avatar.jpg;
in
{
  programs.silentSDDM = {
    enable = true;
    theme = "rei";
  };

  # tmpfiles unescapes \n, so the first rule writes a two line accountsservice file
  systemd.tmpfiles.rules = [
    "f+ /var/lib/AccountsService/users/${vars.username}  0600 root root -  [User]\\nIcon=/var/lib/AccountsService/icons/${vars.username}\\n"
    "L+ /var/lib/AccountsService/icons/${vars.username}  -    -    -    -  ${avatar}"
  ];

  services.displayManager.sddm = {
    enable = true;
    package = lib.mkForce pkgs.kdePackages.sddm;
    enableHidpi = false;
    extraPackages = with pkgs.kdePackages; [
      qtmultimedia
      qtsvg
      qtvirtualkeyboard
      qtimageformats
    ];
  };
}
