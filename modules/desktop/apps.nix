{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    feh
    alacritty
    dmenu
    spotify
    obs-studio
    discord
    qbittorrent

    mpv
    flameshot
    libnotify
    playerctl
    # switching audio output, bluetooth headsets included
    pavucontrol
    # fallback icons for gtk apps
    adwaita-icon-theme
  ];

  programs.localsend.enable = true;

  # saved logins for vscodium, discord and friends
  services.gnome.gnome-keyring.enable = true;

  environment.variables.BROWSER = "zen-beta";
  xdg.mime.defaultApplications = {
    "text/html" = "zen-beta.desktop";
    "application/xhtml+xml" = "zen-beta.desktop";
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "image/png" = "feh.desktop";
    "image/jpeg" = "feh.desktop";
    "image/webp" = "feh.desktop";
    "image/gif" = "mpv.desktop";
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
