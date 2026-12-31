{ pkgs, ... }:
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
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.vfs_cache_pressure" = 50;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.dirty_background_ratio" = 5;
      "vm.dirty_ratio" = 15;
      # bbr keeps speed up better than cubic on lossy wifi
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 75;
  };

  services = {
    # lowers the priority of heavy background apps so the desktop stays smooth
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    earlyoom = {
      enable = true;
      freeMemThreshold = 6;
      freeSwapThreshold = 10;
      extraArgs = [
        "--avoid"
        # nix wrappers show up as ".name-wr..."
        "^\\.?(dwm|Xorg|X|picom|Hyprland|quickshell|kitty|alacritty|dunst|pipewire|wireplumber|systemd|sddm|kwin_wayland|plasmashell)(-w.*)?$"
      ];
    };

    journald.settings.Journal = {
      SystemMaxUse = "200M";
      RuntimeMaxUse = "64M";
    };
  };
}
