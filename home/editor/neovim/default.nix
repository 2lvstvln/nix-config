{ pkgs, lib, theme, ... }:
let
  debugpy = pkgs.python3.withPackages (ps: [ ps.debugpy ]);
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

      nvim-treesitter.withAllGrammars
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

    extraPackages = with pkgs; [
      clang-tools
      cmake-language-server
      cmake-format
      bear

      rust-analyzer
      rustfmt

      gopls
      gofumpt
      gotools
      delve

      zig
      zls

      pyright
      ruff

      typescript-language-server
      vscode-langservers-extracted
      tailwindcss-language-server
      prettier

      jdt-language-server
      kotlin-language-server
      google-java-format
      ktlint
      clojure-lsp
      cljfmt

      csharp-ls
      csharpier
      netcoredbg

      ruby-lsp
      rubocop
      phpactor
      phpPackages.php-cs-fixer
      lua-language-server
      stylua

      haskell-language-server
      ormolu
      ocamlPackages.ocaml-lsp
      ocamlformat
      beamPackages.elixir
      elixir-ls

      dart
      nim
      nimlangserver

      nixd
      nixfmt

      bash-language-server
      shellcheck
      shfmt
      yaml-language-server
      taplo
      marksman
      sqlfluff
      dockerfile-language-server

      gdb

      git
      lazygit
      ripgrep
      fd
      xclip
      wl-clipboard
    ];

    initLua = ''
      vim.g.rice_palette = ${lib.generators.toLua { } theme.ash}
      vim.g.rice_debugpy_python = "${debugpy}/bin/python"
      require("rice")
    '';
  };

  xdg.configFile."nvim/lua/rice".source = ./lua/rice;
}
