{ pkgs, username, ... }:
let
  wallpaper = "/home/${username}/Pictures/wallpaper/wallpaper4.jpg";
in
{
  services.xserver = {
    windowManager.dwm = {
      enable = true;
      package = pkgs.dwm.override { conf = ./config.h; };
    };

    displayManager.sessionCommands = ''
      if [ -f "${wallpaper}" ]; then
        ${pkgs.feh}/bin/feh --no-fehbg --bg-fill "${wallpaper}" &
      fi
    '';
  };
}
