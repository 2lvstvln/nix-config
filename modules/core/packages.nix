{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    neovim
    gh
    btop
    eza
    unzip
    nixfmt
    mpv
    xwinwrap
    flameshot
    libnotify
    playerctl
  ];
}
