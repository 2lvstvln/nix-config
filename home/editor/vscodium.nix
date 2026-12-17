{
  pkgs,
  lib,
  theme,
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

  # ids missing from nixpkgs are skipped
  extensionIds = [
    "llvm-vs-code-extensions.vscode-clangd"
    "vadimcn.vscode-lldb"
    "ms-vscode.cmake-tools"
    "twxs.cmake"
    "ms-vscode.hexeditor"

    "rust-lang.rust-analyzer"
    "golang.go"
    "ziglang.vscode-zig"

    "ms-pyright.pyright"
    "charliermarsh.ruff"

    "esbenp.prettier-vscode"
    "dbaeumer.vscode-eslint"
    "bradlc.vscode-tailwindcss"

    "redhat.java"
    "vscjava.vscode-java-debug"

    "shopify.ruby-lsp"
    "sumneko.lua"

    "haskell.haskell"
    "ocamllabs.ocaml-platform"
    "elixir-lsp.vscode-elixir-ls"

    "dart-code.dart-code"

    "jnoortheen.nix-ide"
    "mkhl.direnv"
    "timonwong.shellcheck"
    "foxundermoon.shell-format"
    "tamasfe.even-better-toml"
    "redhat.vscode-yaml"
    "ms-azuretools.vscode-docker"
    "yzhang.markdown-all-in-one"
    "davidanson.vscode-markdownlint"

    "editorconfig.editorconfig"
    "usernamehw.errorlens"
    "gruntfuggly.todo-tree"
    "eamodio.gitlens"
    "mhutchie.git-graph"

    "catppuccin.catppuccin-vsc"
    "catppuccin.catppuccin-vsc-icons"
  ];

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

        "clangd.path" = "${pkgs.clang-tools}/bin/clangd";
        "clangd.arguments" = clangdArgs;
        "clangd.checkUpdates" = false;
        "clangd.detectExtensionConflicts" = false;
        "cmake.cmakePath" = "${pkgs.cmake}/bin/cmake";
        "cmake.generator" = "Ninja";
        "cmake.configureOnOpen" = false;

        "rust-analyzer.check.command" = "clippy";
        "rust-analyzer.cachePriming.numThreads" = 2;
        "rust-analyzer.lru.capacity" = 64;

        "python.analysis.typeCheckingMode" = "basic";
        "python.analysis.autoImportCompletions" = true;
        "ruff.path" = [ "${pkgs.ruff}/bin/ruff" ];

        "zig.path" = "${pkgs.zig}/bin/zig";
        "zig.zls.path" = "${pkgs.zls}/bin/zls";

        "haskell.manageHLS" = "PATH";

        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "${pkgs.nixd}/bin/nixd";
        "nix.serverSettings".nixd.formatting.command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
        "direnv.restart.automatic" = true;

        "shellcheck.executablePath" = "${pkgs.shellcheck}/bin/shellcheck";

        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;
        "extensions.ignoreRecommendations" = true;
      }
      // formatters;
    };
  };
}
