{ pkgs, ... }:
{
  services.xserver = {
    enable = true;
    videoDrivers = [ "modesetting" ];
    autoRepeatDelay = 200;
    autoRepeatInterval = 25;
    excludePackages = [ pkgs.xterm ];
  };

  services.libinput = {
    enable = true;
    touchpad = {
      tapping = true;
      disableWhileTyping = true;
    };
  };

  hardware.graphics.enable = true;

  # home-manager writes gtk settings through dconf
  programs.dconf.enable = true;
}
