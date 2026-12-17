{ ... }:
{
  documentation = {
    nixos.enable = false;
    info.enable = false;
    man.cache.enable = false;
  };

  programs.command-not-found.enable = false;

  systemd = {
    settings.Manager.DefaultTimeoutStopSec = "10s";
    services.NetworkManager-wait-online.enable = false;
    # earlyoom is the only oom killer, running two at once makes them fight
    oomd.enable = false;
  };

  boot = {
    tmp.cleanOnBoot = true;
    # nixos appends loglevel=4 which beats a loglevel=3 kernel param, so bios acpi errors
    # still reach the screen at boot. this hides them, `journalctl -k` keeps everything
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "udev.log_level=3"
      "nowatchdog"
      "zswap.enabled=0"
    ];
    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.vfs_cache_pressure" = 50;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.dirty_background_ratio" = 5;
      "vm.dirty_ratio" = 15;
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 75;
  };

  services = {
    earlyoom = {
      enable = true;
      freeMemThreshold = 6;
      freeSwapThreshold = 10;
      extraArgs = [
        "--avoid"
        "^(dwm|Xorg|X|picom|alacritty|dunst|pipewire|wireplumber|systemd|sddm)$"
      ];
    };

    journald.settings.Journal = {
      SystemMaxUse = "200M";
      RuntimeMaxUse = "64M";
    };
  };
}
