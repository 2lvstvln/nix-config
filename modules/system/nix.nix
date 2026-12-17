{ vars, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    channel.enable = false;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
      warn-dirty = false;
      fallback = true;
      connect-timeout = 5;
      log-lines = 30;
      http-connections = 50;
      max-substitution-jobs = 32;
      # two parallel builds on 4 cores keep an 8gb machine from running out of memory
      max-jobs = 2;
      cores = 4;
      # big closures overflow the default 64 mib download buffer
      download-buffer-size = 268435456;
      # gc runs by itself during a build when the disk gets this low
      min-free = 2147483648;
      max-free = 8589934592;
    };

    # weekly dedupe instead of auto-optimise-store, which slows every build
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };

    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
  };

  programs.nh = {
    enable = true;
    flake = vars.repo;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = vars.keep;
    };
  };
}
