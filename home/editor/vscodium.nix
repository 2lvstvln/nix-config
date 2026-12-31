{
  pkgs,
  lib,
  theme,
  vars,
  ...
}:
let
  clangdArgs = [
    "--background-index"
    "--background-index-priority=low"
    "-j=2"
    "--pch-storage=disk"
    "--malloc-trim"
    "--clang-tidy"
    "--header-insertion=iwyu"
    "--completion-style=detailed"
    "--function-arg-placeholders"
    "--fallback-style=Google"
    "--query-driver=/nix/store/*-gcc-wrapper-*/bin/*,/nix/store/*-clang-wrapper-*/bin/*,/run/current-system/sw/bin/*"
  ];

  has = name: lib.elem name vars.languages;

  # per entry of vars.languages
  byLanguage = {
    cpp = [
      "llvm-vs-code-extensions.vscode-clangd"
      "vadimcn.vscode-lldb"
      "ms-vscode.cmake-tools"
      "twxs.cmake"
      "ms-vscode.hexeditor"
    ];
    asm = [ "ms-vscode.hexeditor" ];
    rust = [ "rust-lang.rust-analyzer" ];
    go = [ "golang.go" ];
    zig = [ "ziglang.vscode-zig" ];
    python = [
      "ms-pyright.pyright"
      "charliermarsh.ruff"
    ];
    web = [
      "esbenp.prettier-vscode"
      "dbaeumer.vscode-eslint"
      "bradlc.vscode-tailwindcss"
    ];
    jvm = [
      "redhat.java"
      "vscjava.vscode-java-debug"
    ];
    ruby = [ "shopify.ruby-lsp" ];
    lua = [ "sumneko.lua" ];
    functional = [
      "haskell.haskell"
      "ocamllabs.ocaml-platform"
      "elixir-lsp.vscode-elixir-ls"
    ];
    misc = [ "dart-code.dart-code" ];
    config = [
      "timonwong.shellcheck"
      "foxundermoon.shell-format"
      "tamasfe.even-better-toml"
      "redhat.vscode-yaml"
      "ms-azuretools.vscode-docker"
    ];
  };

  # ids missing from nixpkgs are skipped
  extensionIds = [
    "jnoortheen.nix-ide"
    "mkhl.direnv"
    "yzhang.markdown-all-in-one"
    "davidanson.vscode-markdownlint"

    "editorconfig.editorconfig"
    "usernamehw.errorlens"
    "gruntfuggly.todo-tree"
    "eamodio.gitlens"
    "mhutchie.git-graph"

    "catppuccin.catppuccin-vsc"
    "catppuccin.catppuccin-vsc-icons"
  ]
  ++ lib.unique (lib.concatMap (name: byLanguage.${name} or [ ]) vars.languages);

  extensions = lib.filter (e: e != null) (
    map (id: lib.attrByPath (lib.splitString "." id) null pkgs.vscode-extensions) extensionIds
  );

  prettier = "esbenp.prettier-vscode";
  prettierLangs = [
    "javascript"
    "javascriptreact"
    "typescript"
    "typescriptreact"
    "json"
    "jsonc"
    "css"
    "scss"
    "html"
    "markdown"
    "yaml"
  ];

  withFormatter = id: { "editor.defaultFormatter" = id; };
  indent4 = { "editor.tabSize" = 4; };
  tabs = {
    "editor.insertSpaces" = false;
    "editor.tabSize" = 4;
  };
  clangd = "llvm-vs-code-extensions.vscode-clangd";

  formatters =
    builtins.listToAttrs (
      map (l: {
        name = "[${l}]";
        value = withFormatter prettier;
      }) prettierLangs
    )
    // {
      "[c]" = withFormatter clangd // indent4;
      "[cpp]" = withFormatter clangd // indent4;
      "[rust]" = withFormatter "rust-lang.rust-analyzer" // indent4 // { "editor.rulers" = [ 100 ]; };
      "[go]" = withFormatter "golang.go" // tabs;
      "[zig]" = withFormatter "ziglang.vscode-zig" // indent4;
      "[python]" = withFormatter "charliermarsh.ruff" // indent4;
      "[java]" = withFormatter "redhat.java" // indent4;
      "[kotlin]" = indent4;
      "[ruby]" = withFormatter "shopify.ruby-lsp";
      "[lua]" = withFormatter "sumneko.lua";
      "[haskell]" = withFormatter "haskell.haskell";
      "[ocaml]" = withFormatter "ocamllabs.ocaml-platform";
      "[elixir]" = withFormatter "elixir-lsp.vscode-elixir-ls";
      "[dart]" = withFormatter "dart-code.dart-code";
      "[nix]" = withFormatter "jnoortheen.nix-ide";
      "[shellscript]" = withFormatter "foxundermoon.shell-format";
      "[toml]" = withFormatter "tamasfe.even-better-toml";
      "[makefile]" = tabs;
    };
in
{
  programs.vscodium = {
    enable = true;

    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;

      inherit extensions;

      userSettings = {
        "workbench.colorTheme" = "Catppuccin Mocha";
        "workbench.iconTheme" = "catppuccin-mocha";
        "catppuccin.accentColor" = "mauve";
        "catppuccin.colorOverrides".mocha = theme.ash;
        "editor.fontFamily" = "'JetBrainsMono Nerd Font', monospace";
        "editor.fontLigatures" = true;
        "editor.fontSize" = 14;
        "terminal.integrated.fontFamily" = "'JetBrainsMono Nerd Font'";

        "workbench.startupEditor" = "none";
        "workbench.tips.enabled" = false;
        "workbench.enableExperiments" = false;
        "window.menuBarVisibility" = "toggle";
        "breadcrumbs.enabled" = true;
        "explorer.confirmDelete" = false;
        "explorer.compactFolders" = false;

        "editor.formatOnSave" = true;
        "editor.formatOnPaste" = false;
        "editor.detectIndentation" = false;
        "editor.tabSize" = 2;
        "editor.insertSpaces" = true;
        "editor.rulers" = [ 80 ];
        "editor.minimap.enabled" = false;
        "editor.smoothScrolling" = true;
        "editor.cursorSmoothCaretAnimation" = "on";
        "editor.cursorBlinking" = "smooth";
        "editor.linkedEditing" = true;
        "editor.renderWhitespace" = "trailing";
        "editor.stickyScroll.enabled" = true;
        "editor.inlayHints.enabled" = "on";
        "editor.bracketPairColorization.enabled" = true;
        "editor.guides.bracketPairs" = "active";

        "editor.quickSuggestions" = {
          other = "on";
          comments = "off";
          strings = "on";
        };
        "editor.suggestOnTriggerCharacters" = true;
        "editor.acceptSuggestionOnEnter" = "on";
        "editor.tabCompletion" = "on";
        "editor.snippetSuggestions" = "top";
        "editor.suggest.preview" = true;
        "editor.suggest.insertMode" = "replace";
        "editor.suggest.showStatusBar" = true;
        "editor.parameterHints.enabled" = true;
        "editor.inlineSuggest.enabled" = true;
        "editor.wordBasedSuggestions" = "matchingDocuments";

        "files.autoSave" = "onFocusChange";
        "files.trimTrailingWhitespace" = true;
        "files.insertFinalNewline" = true;
        "files.trimFinalNewlines" = true;
        "files.eol" = "\n";
        "files.watcherExclude" = {
          "**/.git/objects/**" = true;
          "**/node_modules/**" = true;
          "**/target/**" = true;
          "**/result/**" = true;
          "**/.direnv/**" = true;
          "**/.cache/**" = true;
        };
        "search.exclude" = {
          "**/node_modules" = true;
          "**/target" = true;
          "**/build" = true;
          "**/result" = true;
        };

        "git.autofetch" = true;
        "typescript.disableAutomaticTypeAcquisition" = true;
        "git.confirmSync" = false;
        "git.enableSmartCommit" = true;

        "terminal.integrated.scrollback" = 10000;
        "terminal.integrated.cursorBlinking" = true;

        "clangd.arguments" = clangdArgs;
        "clangd.checkUpdates" = false;
        "clangd.detectExtensionConflicts" = false;
        "cmake.generator" = "Ninja";
        "cmake.configureOnOpen" = false;

        "rust-analyzer.check.command" = "clippy";
        "rust-analyzer.cachePriming.numThreads" = 2;
        "rust-analyzer.lru.capacity" = 64;

        "python.analysis.typeCheckingMode" = "basic";
        "python.analysis.autoImportCompletions" = true;


        "haskell.manageHLS" = "PATH";

        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "${pkgs.nixd}/bin/nixd";
        "nix.serverSettings".nixd.formatting.command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
        "direnv.restart.automatic" = true;

        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;
        "extensions.ignoreRecommendations" = true;
      }
      // lib.optionalAttrs (has "cpp") {
        "clangd.path" = "${pkgs.clang-tools}/bin/clangd";
        "cmake.cmakePath" = "${pkgs.cmake}/bin/cmake";
      }
      // lib.optionalAttrs (has "python") { "ruff.path" = [ "${pkgs.ruff}/bin/ruff" ]; }
      // lib.optionalAttrs (has "zig") {
        "zig.path" = "${pkgs.zig}/bin/zig";
        "zig.zls.path" = "${pkgs.zls}/bin/zls";
      }
      // lib.optionalAttrs (has "config") {
        "shellcheck.executablePath" = "${pkgs.shellcheck}/bin/shellcheck";
      }
      // formatters;
    };
  };
}
