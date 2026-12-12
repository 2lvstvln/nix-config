{ ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    warn-dirty = false;
    fallback = true;
    connect-timeout = 5;
    log-lines = 30;
    # big closures overflow the default 64 mib download buffer
    download-buffer-size = 268435456;
  };

  # dedupe weekly, auto-optimise-store slows every build
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.daemonCPUSchedPolicy = "idle";
  nix.daemonIOSchedClass = "idle";
}
