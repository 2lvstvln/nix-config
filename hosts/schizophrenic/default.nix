{ vars, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./tuning.nix
    ../../modules
  ];

  networking = {
    hostName = vars.hostname;
    networkmanager.enable = true;
  };

  time.timeZone = "Asia/Jakarta";

  system.stateVersion = "26.11";
}
