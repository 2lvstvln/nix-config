{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    feh
    st
    alacritty
    dmenu
    spotify
    obs-studio
    discord
    qbittorrent

    mpv
    xwinwrap
    flameshot
    libnotify
    playerctl
  ];

  programs.localsend.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
