{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    nautilus
    libmtp
    ffmpegthumbnailer
  ];

  services.gnome.sushi.enable = true;
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "alacritty";
  };
  xdg.mime.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";

  services.udev.packages = [ pkgs.libmtp ];
  services.udisks2.enable = true;
  services.gvfs.enable = true;
}
