{ pkgs, lib, ... }:
let
  groups = with pkgs; {
    core = [
      neovim
      gh
      btop
      eza
      unzip
      nixfmt
    ];

    binary = [
      radare2
      patchelf
      elfutils
      file
      xxd
      hexyl
      strace
      ltrace
    ];

    profiling = [
      perf
      hyperfine
      heaptrack
    ];

    automation = [
      xdotool
      scrot
      xclip
      tesseract
    ];

    git = [
      git-lfs
      lazygit
      delta
    ];

    runners = [
      just
      watchexec
      entr
    ];

    database = [
      sqlite
      postgresql
    ];

    network = [
      curl
      wget
      httpie
      grpcurl
      protobuf
      buf
      nmap
      mtr
      dig
    ];

    cli = [
      ripgrep
      fd
      fzf
      bat
      jq
      yq-go
      tree
      tldr
      htop
      ncdu
      lsof
      tmux
      zip
      p7zip
      man-pages
      man-pages-posix
    ];

    docs = [
      pandoc
      tectonic
    ];

    infra = [
      podman-compose
      nix-index
      nvd
    ];
  };

  enable = [
    "core"
    "binary"
    "profiling"
    "automation"
    "git"
    "runners"
    "database"
    "network"
    "cli"
    "docs"
    "infra"
  ];
in
{
  environment.systemPackages = lib.concatMap (name: groups.${name}) enable;
}
