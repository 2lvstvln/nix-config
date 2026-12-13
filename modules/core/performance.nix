{ ... }:
{
  documentation = {
    nixos.enable = false;
    info.enable = false;
  };

  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";

  # nothing orders after network-online, so booting never waits for it
  systemd.services.NetworkManager-wait-online.enable = false;

  # zram swap is cheap, so prefer it over dropping page cache
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
  };
}
