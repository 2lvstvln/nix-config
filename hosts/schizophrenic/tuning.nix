{ lib, ... }:
{
  boot = {
    kernelParams = [ "amd_pstate=active" ];
    # the amd tco watchdog is unused, nowatchdog covers the rest
    blacklistedKernelModules = [ "sp5100_tco" ];
    # mt7902 can panic when the charger is plugged in, keeping aspm off for it should help
    extraModprobeConfig = ''
      options mt7921e disable_aspm=Y
      options cfg80211 ieee80211_regdom=ID
    '';
  };

  # wifi power saving causes lag spikes and random drops
  networking.networkmanager.wifi.powersave = false;

  hardware = {
    enableRedistributableFirmware = true;
    amdgpu.initrd.enable = true;
  };

  environment.variables = {
    MESA_SHADER_CACHE_MAX_SIZE = "2G";
    LIBVA_DRIVER_NAME = "radeonsi";
    VDPAU_DRIVER = "radeonsi";
  };

  services.tlp = {
    enable = true;
    settings = {
      CPU_DRIVER_OPMODE_ON_AC = "active";
      CPU_DRIVER_OPMODE_ON_BAT = "active";
      # in active mode the "performance" governor locks epp, so the values below need this
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1;
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "balanced";
      PCIE_ASPM_ON_BAT = "powersave";
      USB_AUTOSUSPEND = 1;
      # plugged in most of the day? uncomment to stop charging at 80% and age the battery slower,
      # then check with `sudo tlp-stat -b` that this model supports it
      # STOP_CHARGE_THRESH_BAT0 = 80;
      # tlp turns this on by default on battery
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "off";
    };
  };

  # merged with the options from hardware-configuration.nix
  fileSystems = lib.genAttrs [ "/" "/home" "/nix" "/var/log" ] (_: {
    options = [
      "noatime"
      "compress=zstd:1"
    ];
  });

  services = {
    fstrim.enable = true;
    # every subvolume lives on one btrfs filesystem, scrubbing "/" covers all of them
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };
  };
}
