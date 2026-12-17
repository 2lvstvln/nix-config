{ pkgs, lib, ... }:
let
  groups = with pkgs; {
    cpp = [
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

    asm = [
      nasm
      yasm
      binutils
      gcc-arm-embedded
      openocd
      qemu
    ];

    rust = [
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

    go = [
      go
      gopls
      delve
      gotools
      golangci-lint
    ];

    zig = [
      zig
      zls
    ];

    python = [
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

    web = [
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

    jvm = [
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

    dotnet = [
      dotnet-sdk
    ];

    scripting = [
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

    functional = [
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

    misc = [
      julia-bin
      dart
      nim
    ];

    wasm = [
      wasmtime
      wabt
      binaryen
      wasm-pack
    ];

    config = [
      shellcheck
      shfmt
      bash-language-server
      yaml-language-server
      taplo
      marksman
      dockerfile-language-server
      sqlfluff
      nixd
    ];
  };

  enable = [
    "cpp"
    "asm"
    "rust"
    "go"
    "zig"
    "python"
    "web"
    "jvm"
    "dotnet"
    "scripting"
    "functional"
    "misc"
    "wasm"
    "config"
  ];
in
{
  environment.systemPackages = lib.concatMap (name: groups.${name}) enable;
}
