# plasma 6 as a second session next to dwm, pick it on the login screen
{
  pkgs,
  lib,
  vars,
  ...
}:
{
  services.desktopManager.plasma6.enable = true;

  # the plasma module turns on a wayland greeter, keep the x11 one silentSDDM already runs on
  services.displayManager.sddm.wayland.enable = false;

  # plasma turns these on by default: the first clashes with tlp, the second with lean.nix
  services.power-profiles-daemon.enable = false;
  services.orca.enable = false;

  # lean: no akonadi (kmail, korganizer) and no second music player
  programs.kde-pim.enable = false;
  environment.plasma6.excludePackages = [ pkgs.kdePackages.elisa ];

  # games.nix sets gtk for every desktop, plasma needs its own portal for screen sharing
  xdg.portal.config.kde = {
    default = [ "kde" ];
    "org.freedesktop.impl.portal.Settings" = [
      "kde"
      "gtk"
    ];
  };

  home-manager = {
    # plasma may rewrite the gtk files home-manager links, let a rebuild replace an old .bak
    overwriteBackup = true;

    users.${vars.username}.systemd.user.services = {
      # plasma has its own notifications and compositor
      dunst.Unit.ConditionEnvironment = [ "!XDG_CURRENT_DESKTOP=KDE" ];
    };
  };

  systemd.user.services.picom = lib.mkIf vars.glass {
    unitConfig.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";
  };
}
