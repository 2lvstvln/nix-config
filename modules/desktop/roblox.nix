{ pkgs, ... }:
{
  services.flatpak.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "gtk";
  };

  systemd.services.install-sober = {
    description = "Install Sober (Roblox) via Flatpak";
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    # no network ordering, it would delay boot even when the condition skips the unit, so retry instead
    unitConfig.ConditionPathExists = "!/var/lib/flatpak/app/org.vinegarhq.Sober";
    startLimitIntervalSec = 0;
    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      RestartSec = 30;
    };
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
      flatpak info org.vinegarhq.Sober >/dev/null 2>&1 \
        || flatpak install -y --noninteractive flathub org.vinegarhq.Sober
    '';
  };
}
