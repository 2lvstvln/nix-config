# brainfuck rice: hyprland + quickshell, a third session next to dwm and plasma.
# the user side lives in home/desktop/brainfuck
{
  pkgs,
  lib,
  vars,
  ...
}:
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;

  environment.systemPackages = with pkgs; [
    quickshell
    kitty
    hyprpicker
    hypridle
    cliphist
    wl-clipboard
    curl
    jq
    grim
    slurp
    brightnessctl
    xdg-utils
    papirus-icon-theme
    qt6.qtquick3d
  ];

  # lets quickshell find the QtQuick3D module used by the anatomy atlas
  environment.sessionVariables.QML2_IMPORT_PATH = [ "${pkgs.qt6.qtquick3d}/lib/qt-6/qml" ];

  fonts.packages = with pkgs; [
    eb-garamond
    ibm-plex
  ];

  # games.nix makes gtk the default portal, which cannot share the screen on hyprland
  xdg.portal.config.hyprland.default = [
    "hyprland"
    "gtk"
  ];

  # quickshell is the notification server here, dunst would take the name first
  home-manager.users.${vars.username}.systemd.user.services.dunst.Unit.ConditionEnvironment = [
    "!XDG_CURRENT_DESKTOP=Hyprland"
  ];

  systemd.user.services.picom = lib.mkIf vars.glass {
    unitConfig.ConditionEnvironment = [ "!XDG_CURRENT_DESKTOP=Hyprland" ];
  };
}
