local function glyph(code) return vim.fn.nr2char(code) end

local wpm = require("rice.wpm")
wpm.setup()

require("notify").setup({
  background_colour = "#000000",
  stages = "fade_in_slide_out",
  render = "compact",
  timeout = 2500,
})

require("noice").setup({
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
      ["cmp.entry.get_documentation"] = true,
    },
    signature = { enabled = false }, -- cmp signature help handles it
  },
  routes = {
    { filter = { event = "msg_show", kind = "", find = "written" }, opts = { skip = true } },
    { filter = { event = "msg_show", kind = "search_count" }, opts = { skip = true } },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true,
  },
})

local round_l, round_r = glyph(0xe0b6), glyph(0xe0b4)
require("lualine").setup({
  options = {
    theme = "catppuccin",
    globalstatus = true,
    component_separators = "",
    section_separators = { left = round_r, right = round_l },
  },
  sections = {
    lualine_a = { { "mode", separator = { left = round_l, right = round_r } } },
    lualine_b = { "branch", "diff" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = {
      "diagnostics",
      {
        function()
          local names = {}
          for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
            table.insert(names, c.name)
          end
          return table.concat(names, " ")
        end,
        icon = glyph(0xf085),
      },
    },
    lualine_y = {
      { function() return wpm.value() .. " wpm" end, icon = glyph(0xf11c) },
      "filetype",
    },
    lualine_z = { { "location", separator = { left = round_l, right = round_r } } },
  },
})

-- catppuccin ships bufferline highlights, the getter name differs between versions
local bufferline_hl
local ok, cb = pcall(require, "catppuccin.groups.integrations.bufferline")
if ok then
  local get = cb.get_theme or cb.get
  if get then bufferline_hl = get() end
end

require("bufferline").setup({
  options = {
    diagnostics = "nvim_lsp",
    separator_style = "thin",
    always_show_bufferline = false,
    close_command = "bdelete! %d",
    offsets = {
      { filetype = "oil", text = "Files", highlight = "Directory", separator = true },
    },
  },
  highlights = bufferline_hl,
})

require("ibl").setup({
  indent = { char = "│" },
  scope = { enabled = true, show_start = false, show_end = false },
})

require("treesitter-context").setup({ max_lines = 3 })

require("todo-comments").setup()
require("nvim-highlight-colors").setup({ render = "virtual", enable_tailwind = true })
require("render-markdown").setup({})

local wk = require("which-key")
wk.setup({ delay = 300 })
wk.add({
  { "<leader>f", group = "find" },
  { "<leader>c", group = "code" },
  { "<leader>d", group = "debug" },
  { "<leader>g", group = "git" },
  { "<leader>h", group = "git hunk" },
  { "<leader>x", group = "diagnostics" },
  { "<leader>b", group = "buffer" },
  { "<leader>s", group = "search and replace" },
  { "<leader>u", group = "toggle" },
  { "<leader>q", group = "session" },
  { "<leader>w", group = "window" },
})

local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

dashboard.section.header.val = {
  "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
  "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
  "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
  "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
  "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
  "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

local function btn(key, code, label, cmd)
  return dashboard.button(key, glyph(code) .. "  " .. label, cmd)
end

dashboard.section.buttons.val = {
  btn("f", 0xf002, "Find file", "<cmd>Telescope find_files<cr>"),
  btn("g", 0xf15c, "Find text", "<cmd>Telescope live_grep<cr>"),
  btn("r", 0xf1da, "Recent files", "<cmd>Telescope oldfiles<cr>"),
  btn("e", 0xf07b, "File explorer", "<cmd>Oil<cr>"),
  btn("n", 0xf15b, "New file", "<cmd>enew<cr>"),
  btn("s", 0xf0c7, "Restore session", "<cmd>lua require('rice.util').late(); require('persistence').load()<cr>"),
  btn("q", 0xf011, "Quit", "<cmd>qa<cr>"),
}

local v = vim.version()
dashboard.section.footer.val = ("nvim %d.%d.%d"):format(v.major, v.minor, v.patch)

alpha.setup(dashboard.opts)
