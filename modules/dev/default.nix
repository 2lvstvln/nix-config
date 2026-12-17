{ pkgs, ... }:
{
  imports = [
    ./languages.nix
    ./tools.nix
  ];

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glib
      libGL
      libx11
      libxext
      libxrender
      libxi
      libxrandr
      libxcursor
      libxcb
      libxkbcommon
      fontconfig
      freetype
      openssl
      curl
      libffi
      ncurses
      readline
      sqlite
      bzip2
      xz
      zstd
      libuv
      expat
      libpng
      libjpeg
      dbus
      vulkan-loader
    ];
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git.enable = true;

  # rr and perf need perf_event_paranoid <= 1, the default is 2
  boot.kernel.sysctl."kernel.perf_event_paranoid" = 1;

  documentation.dev.enable = true;
  environment.localBinInPath = true;

  environment.variables = {
    RUST_BACKTRACE = "1";
    CMAKE_GENERATOR = "Ninja";
    CMAKE_EXPORT_COMPILE_COMMANDS = "1";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DENO_NO_UPDATE_CHECK = "1";
  };
}
