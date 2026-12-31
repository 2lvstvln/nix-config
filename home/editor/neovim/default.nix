{
  pkgs,
  lib,
  theme,
  vars,
  ...
}:
let
  debugpy = pkgs.python3.withPackages (ps: [ ps.debugpy ]);
  has = name: lib.elem name vars.languages;

  # language servers and formatters, per entry of vars.languages
  tools = with pkgs; {
    cpp = [
      clang-tools
      cmake-language-server
      cmake-format
      bear
      gdb
    ];
    asm = [ gdb ];
    rust = [
      rust-analyzer
      rustfmt
    ];
    go = [
      gopls
      gofumpt
      gotools
      delve
    ];
    zig = [
      zig
      zls
    ];
    python = [
      pyright
      ruff
    ];
    web = [
      typescript-language-server
      vscode-langservers-extracted
      tailwindcss-language-server
      prettier
    ];
    jvm = [
      jdt-language-server
      kotlin-language-server
      google-java-format
      ktlint
      clojure-lsp
      cljfmt
    ];
    dotnet = [
      csharp-ls
      csharpier
      netcoredbg
    ];
    ruby = [
      ruby-lsp
      rubocop
    ];
    php = [
      phpactor
      phpPackages.php-cs-fixer
    ];
    lua = [
      lua-language-server
      stylua
    ];
    functional = [
      haskell-language-server
      ormolu
      ocamlPackages.ocaml-lsp
      ocamlformat
      beamPackages.elixir
      elixir-ls
    ];
    misc = [
      dart
      nim
      nimlangserver
    ];
    config = [
      bash-language-server
      shellcheck
      shfmt
      yaml-language-server
      taplo
      marksman
      sqlfluff
      dockerfile-language-server
    ];
  };

  # treesitter parsers, per entry of vars.languages
  grammars = {
    cpp = [ "c" "cpp" "cmake" "make" ];
    asm = [ "asm" ];
    rust = [ "rust" ];
    go = [ "go" "gomod" ];
    zig = [ "zig" ];
    python = [ "python" ];
    web = [ "javascript" "typescript" "tsx" "html" "css" ];
    jvm = [ "java" "kotlin" "clojure" "scala" ];
    dotnet = [ "c_sharp" ];
    ruby = [ "ruby" ];
    php = [ "php" ];
    functional = [ "haskell" "ocaml" "elixir" "erlang" "commonlisp" ];
    misc = [ "julia" "dart" "nim" ];
    config = [ "bash" "yaml" "toml" "dockerfile" "sql" ];
  };

  pick = set: lib.unique (lib.concatMap (name: set.${name} or [ ]) vars.languages);

  parsers = [
    "nix"
    "lua"
    "vim"
    "vimdoc"
    "query"
    "markdown"
    "markdown_inline"
    "json"
    "regex"
    "diff"
    "gitcommit"
  ]
  ++ pick grammars;
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    withNodeJs = false;
    withPython3 = false;
    withRuby = false;

    plugins = with pkgs.vimPlugins; [
      catppuccin-nvim
      lualine-nvim
      bufferline-nvim
      nvim-web-devicons
      noice-nvim
      nui-nvim
      nvim-notify
      indent-blankline-nvim
      alpha-nvim
      which-key-nvim
      todo-comments-nvim
      nvim-highlight-colors
      render-markdown-nvim

      telescope-nvim
      telescope-fzf-native-nvim
      plenary-nvim
      oil-nvim
      harpoon2
      flash-nvim
      persistence-nvim

      nvim-surround
      mini-ai
      nvim-autopairs
      nvim-ts-autotag
      vim-illuminate
      nvim-spectre
      undotree

      gitsigns-nvim
      diffview-nvim

      toggleterm-nvim
      trouble-nvim

      (nvim-treesitter.withPlugins (p: map (name: p.${name}) (lib.unique parsers)))
      nvim-treesitter-context
      nvim-treesitter-textobjects

      nvim-lspconfig
      clangd_extensions-nvim
      SchemaStore-nvim

      nvim-cmp
      cmp-nvim-lsp
      cmp-buffer
      cmp-path
      cmp-nvim-lsp-signature-help
      luasnip
      cmp_luasnip
      friendly-snippets
      lspkind-nvim

      conform-nvim

      nvim-dap
      nvim-dap-ui
      nvim-dap-virtual-text
      nvim-dap-python
      nvim-nio
    ];

    extraPackages =
      pick tools
      ++ (with pkgs; [
        nixd
        nixfmt
        git
        lazygit
        ripgrep
        fd
        xclip
      ]);

    initLua = ''
      vim.g.rice_palette = ${lib.generators.toLua { } theme.ash}
      ${lib.optionalString (has "python") ''vim.g.rice_debugpy_python = "${debugpy}/bin/python"''}
      require("rice")
    '';
  };

  xdg.configFile."nvim/lua/rice".source = ./lua/rice;
}
