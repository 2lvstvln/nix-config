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

  # a desktop environment would set these up, plain dwm has to ask:
  # session variables for dbus and systemd services, svg icons, tls for glib apps
  services.xserver.updateDbusEnvironment = true;
  programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
  services.gnome.glib-networking.enable = true;
}
