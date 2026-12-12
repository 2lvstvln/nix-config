require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,
  float = { transparent = true },
  term_colors = true,
  -- catppuccin slots are reused for the ash palette so every integration keeps working
  color_overrides = {
    mocha = {
      rosewater = "#c9b8b8", flamingo = "#c4a9a9", pink = "#dfe6ee", mauve = "#a8c0d6",
      red = "#c27a7a", maroon = "#b38888", peach = "#c8a27a", yellow = "#c4b28a",
      green = "#8fa88f", teal = "#86a8a6", sky = "#8fb0b8", sapphire = "#8aa6b8",
      blue = "#8a9bb4", lavender = "#a3a8c9",
      text = "#d4d4da", subtext1 = "#b8b8c2", subtext0 = "#a0a0aa",
      overlay2 = "#8e8e99", overlay1 = "#74747e", overlay0 = "#5c5c66",
      surface2 = "#3a3a42", surface1 = "#2a2a31", surface0 = "#1a1a1f",
      base = "#0c0c0f", mantle = "#09090b", crust = "#060608",
    },
  },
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
