{ username, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    channel.enable = false;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      warn-dirty = false;
      fallback = true;
      connect-timeout = 5;
      log-lines = 30;
      http-connections = 50;
      max-substitution-jobs = 32;
      # big closures overflow the default 64 mib download buffer
      download-buffer-size = 268435456;
      # gc runs by itself during a build when the disk gets this low
      min-free = 2147483648;
      max-free = 8589934592;
    };

    # dedupe weekly, auto-optimise-store slows every build
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
  };

  programs.nh = {
    enable = true;
    flake = "/home/${username}/nix-config";
  };
}
