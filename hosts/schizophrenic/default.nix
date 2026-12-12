{ hostname, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  networking = {
    hostName = hostname;
    networkmanager.enable = true;
  };

  time.timeZone = "Asia/Jakarta";

  hardware.enableRedistributableFirmware = true;
  zramSwap.enable = true;
  services.tlp.enable = true;
  services.fstrim.enable = true;

  # extra options merge with the ones in hardware-configuration.nix
  fileSystems = lib.genAttrs [ "/" "/home" "/nix" "/var/log" ] (_: {
    options = [
      "noatime"
      "compress=zstd:1"
    ];
  });

  system.stateVersion = "26.11";
}
