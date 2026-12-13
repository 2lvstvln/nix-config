local function group(name)
  return vim.api.nvim_create_augroup("rice_" .. name, { clear = true })
end

local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
  group = group("yank"),
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

local indent = {
  c = 4,
  cpp = 4,
  python = 4,
  rust = 4,
  zig = 4,
  java = 4,
  kotlin = 4,
  cs = 4,
  php = 4,
  nim = 4,
}

autocmd("FileType", {
  group = group("indent"),
  pattern = vim.tbl_keys(indent),
  callback = function(ev)
    local n = indent[ev.match]
    vim.bo.shiftwidth = n
    vim.bo.tabstop = n
    vim.bo.softtabstop = n
  end,
})

autocmd("FileType", {
  group = group("tabs"),
  pattern = { "go", "gomod", "gowork", "make" },
  callback = function()
    vim.bo.expandtab = false
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
  end,
})

autocmd("FileType", {
  group = group("ruler"),
  pattern = "rust",
  callback = function() vim.opt_local.colorcolumn = "100" end,
})

autocmd("FileType", {
  group = group("prose"),
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

autocmd("FileType", {
  group = group("formatoptions"),
  callback = function() vim.opt_local.formatoptions:remove({ "c", "r", "o" }) end,
})

autocmd("FileType", {
  group = group("close_q"),
  pattern = { "help", "qf", "man", "notify", "checkhealth", "lspinfo", "dap-float", "spectre_panel" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end,
})

autocmd("BufReadPost", {
  group = group("last_pos"),
  callback = function(ev)
    if vim.fn.expand("%:t") == "COMMIT_EDITMSG" then return end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("BufWritePre", {
  group = group("mkdir"),
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then return end
    local file = vim.uv.fs_realpath(ev.match) or ev.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then vim.cmd("checktime") end
  end,
})

autocmd("VimResized", {
  group = group("resize"),
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})
