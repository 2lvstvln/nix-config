local prettier = { "prettier" }

require("conform").setup({
  formatters_by_ft = {
    c = { "clang-format" },
    cpp = { "clang-format" },
    rust = { "rustfmt" },
    go = { "goimports", "gofumpt" },
    zig = { "zigfmt" },
    cmake = { "cmake_format" },

    python = { "ruff_organize_imports", "ruff_format" },
    ruby = { "rubocop" },
    php = { "php_cs_fixer" },
    lua = { "stylua" },
    sh = { "shfmt" },
    bash = { "shfmt" },

    java = { "google-java-format" },
    kotlin = { "ktlint" },
    clojure = { "cljfmt" },
    cs = { "csharpier" },

    haskell = { "ormolu" },
    ocaml = { "ocamlformat" },
    elixir = { "mix" },

    dart = { "dart_format" },
    nim = { "nimpretty" },
    nix = { "nixfmt" },

    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    css = prettier,
    scss = prettier,
    html = prettier,

    json = prettier,
    jsonc = prettier,
    yaml = prettier,
    markdown = prettier,
    toml = { "taplo" },
    sql = { "sqlfluff" },
  },
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(buf)
    if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then return end
    return { timeout_ms = 2000, lsp_format = "fallback" }
  end,
})

vim.api.nvim_create_user_command("FormatToggle", function(opts)
  if opts.bang then
    vim.b.disable_autoformat = not vim.b.disable_autoformat
  else
    vim.g.disable_autoformat = not vim.g.disable_autoformat
  end
end, { bang = true, desc = "Toggle format on save" })
