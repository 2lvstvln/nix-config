require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,
  float = { transparent = true },
  term_colors = true,
  color_overrides = { mocha = vim.g.rice_palette },
  styles = {
    comments = { "italic" },
    conditionals = { "italic" },
  },
  integrations = {
    alpha = true,
    cmp = true,
    flash = true,
    gitsigns = true,
    indent_blankline = { enabled = true },
    native_lsp = { enabled = true },
    noice = true,
    notify = true,
    telescope = { enabled = true },
    treesitter = true,
    treesitter_context = true,
    trouble = true,
    which_key = true,
  },
  custom_highlights = function(c)
    return {
      FloatBorder = { fg = c.mauve },
      TelescopeBorder = { fg = c.mauve },
      TelescopePromptBorder = { fg = c.pink },
      CursorLineNr = { fg = c.mauve, style = { "bold" } },
      WinSeparator = { fg = c.surface1 },
      ColorColumn = { bg = c.surface0 },
      IlluminatedWordText = { bg = c.surface1 },
      IlluminatedWordRead = { bg = c.surface1 },
      IlluminatedWordWrite = { bg = c.surface1 },
    }
  end,
})

vim.cmd.colorscheme("catppuccin")
