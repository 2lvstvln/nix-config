{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    feh
    st
    dmenu
    spotify
    obs-studio
    discord
  ];

  programs.localsend.enable = true;
}
