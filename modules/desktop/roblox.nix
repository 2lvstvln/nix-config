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
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    # skipped once installed, so boot never waits for the network
    unitConfig.ConditionPathExists = "!/var/lib/flatpak/app/org.vinegarhq.Sober";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
      flatpak info org.vinegarhq.Sober >/dev/null 2>&1 \
        || flatpak install -y --noninteractive flathub org.vinegarhq.Sober
    '';
  };
}
