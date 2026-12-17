-- not needed for the first screen: loaded right after the ui draws, or on demand by keymaps

local function glyph(code) return vim.fn.nr2char(code) end

local telescope = require("telescope")
telescope.setup({
  defaults = {
    prompt_prefix = " " .. glyph(0xf002) .. "  ",
    selection_caret = "▍ ",
    sorting_strategy = "ascending",
    winblend = 10,
    borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
    layout_config = {
      prompt_position = "top",
      horizontal = { preview_width = 0.55 },
    },
    file_ignore_patterns = {
      "node_modules/",
      "%.git/",
      "^build/",
      "^target/",
      "^dist/",
      "^result/",
      "%.cache/",
    },
    vimgrep_arguments = {
      "rg",
      "--color=never",
      "--no-heading",
      "--with-filename",
      "--line-number",
      "--column",
      "--smart-case",
      "--hidden",
      "--glob",
      "!.git/",
    },
  },
  pickers = {
    find_files = { hidden = true },
  },
})
telescope.load_extension("fzf")

require("ibl").setup({
  indent = { char = "│" },
  scope = { enabled = true, show_start = false, show_end = false },
})
require("treesitter-context").setup({ max_lines = 3 })
require("todo-comments").setup()
require("nvim-highlight-colors").setup({ render = "virtual", enable_tailwind = true })
require("render-markdown").setup({})

require("diffview").setup({})
require("spectre").setup()
require("harpoon"):setup()
require("persistence").setup()
require("trouble").setup()

require("rice.format")
require("rice.debug")
