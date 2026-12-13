{ pkgs, lib, ... }:

let
  cpp = with pkgs; [
    gcc
    gnumake
    cmake
    ninja
    meson
    autoconf
    automake
    libtool
    pkg-config
    ccache
    mold
    gdb
    lldb
    rr
    valgrind
    clang-tools
    cppcheck
    cmake-language-server
    bear
    universal-ctags
    doxygen
  ];

  asm = with pkgs; [
    nasm
    yasm
    binutils
    gcc-arm-embedded
    openocd
    qemu
  ];

  rust = with pkgs; [
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    bacon
    cargo-watch
    cargo-edit
    cargo-audit
    cargo-expand
    cargo-nextest
    cargo-outdated
    cargo-flamegraph
    sccache
  ];

  golang = with pkgs; [
    go
    gopls
    delve
    gotools
    golangci-lint
  ];

  ziglang = with pkgs; [
    zig
    zls
  ];

  python = with pkgs; [
    (python3.withPackages (
      ps: with ps; [
        pip
        virtualenv
        numpy
        scipy
        pandas
        matplotlib
        pillow
        opencv4
        pyautogui
        pynput
        mss
        pytesseract
        tkinter
        requests
        beautifulsoup4
        pyyaml
        rich
        tqdm
        pytest
        ipython
      ]
    ))
    uv
    ruff
    black
    mypy
    pyright
  ];

  web = with pkgs; [
    nodejs
    pnpm
    yarn
    bun
    deno
    typescript
    typescript-language-server
    vscode-langservers-extracted
    eslint
    prettier
  ];

  jvm = with pkgs; [
    maven
    gradle
    jdt-language-server
    kotlin
    kotlin-language-server
    scala
    sbt
    clojure
    leiningen
    clojure-lsp
  ];

  dotnet = with pkgs; [
    dotnet-sdk
  ];

  scripting = with pkgs; [
    ruby
    rubocop
    php
    phpPackages.composer
    perl
    lua5_4
    luajit
    luarocks
    lua-language-server
    stylua
  ];

  functional = with pkgs; [
    ghc
    cabal-install
    stack
    haskell-language-server
    ocaml
    dune_3
    opam
    ocamlformat
    ocamlPackages.ocaml-lsp
    beamPackages.elixir
    beamPackages.erlang
    rebar3
    elixir-ls
    sbcl
  ];

  misc-langs = with pkgs; [
    julia-bin
    dart
    nim
  ];

  wasm = with pkgs; [
    wasmtime
    wabt
    binaryen
    wasm-pack
  ];

  shell-and-config = with pkgs; [
    shellcheck
    shfmt
    bash-language-server
    yaml-language-server
    taplo
    marksman
    dockerfile-language-server
    sqlfluff
    nil
  ];

  binary-tools = with pkgs; [
    radare2
    patchelf
    elfutils
    file
    xxd
    hexyl
    strace
    ltrace
  ];

  profiling = with pkgs; [
    perf
    hyperfine
    heaptrack
  ];

  gui-automation = with pkgs; [
    xdotool
    scrot
    xclip
    tesseract
  ];

  vcs = with pkgs; [
    git-lfs
    lazygit
    delta
  ];

  runners = with pkgs; [
    just
    watchexec
    entr
  ];

  database = with pkgs; [
    sqlite
    postgresql
  ];

  network = with pkgs; [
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

  cli = with pkgs; [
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

  docs = with pkgs; [
    pandoc
    tectonic
  ];

  infra = with pkgs; [
    docker-compose
    nix-index
    nvd
  ];
in
{
  environment.systemPackages = lib.concatLists [
    cpp
    asm
    rust
    golang
    ziglang
    python
    web
    jvm
    dotnet
    scripting
    functional
    misc-langs
    wasm
    shell-and-config
    binary-tools
    profiling
    gui-automation
    vcs
    runners
    database
    network
    cli
    docs
    infra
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
  virtualisation.podman.enable = true;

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
