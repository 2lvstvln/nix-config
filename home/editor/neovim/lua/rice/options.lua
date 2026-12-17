vim.g.mapleader = " "
vim.g.maplocalleader = " "

for _, name in ipairs({ "netrw", "netrwPlugin", "tutor_mode_plugin", "2html_plugin" }) do
  vim.g["loaded_" .. name] = 1
end

local o = vim.opt

o.number = true
o.relativenumber = true
o.termguicolors = true
o.signcolumn = "yes"
o.cursorline = true
o.synmaxcol = 240
o.colorcolumn = "80"
o.showmode = false
o.laststatus = 3
o.wrap = false
o.breakindent = true
o.scrolloff = 8
o.sidescrolloff = 8
o.smoothscroll = true
o.pumheight = 12
o.pumblend = 10
o.winblend = 10
o.winborder = "rounded"
o.fillchars = { eob = " ", fold = " " }
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.shortmess:append({ W = true, I = true, c = true, C = true })

o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.confirm = true
o.autowrite = true
o.updatetime = 200
o.timeoutlen = 300
o.jumpoptions = "view"
o.virtualedit = "block"
o.inccommand = "split"
o.wildmode = "longest:full,full"
o.completeopt = "menu,menuone,noselect"
o.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "folds" }

o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"

o.ignorecase = true
o.smartcase = true
o.grepprg = "rg --vimgrep --smart-case --hidden"
o.grepformat = "%f:%l:%c:%m"

o.diffopt:append({ "algorithm:histogram", "linematch:60" })

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true

o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""
o.foldlevel = 99
o.foldlevelstart = 99
