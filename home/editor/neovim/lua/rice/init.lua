vim.loader.enable()

-- order matters: options -> theme -> the rest
require("rice.options")
require("rice.theme")
require("rice.ui")
require("rice.editor")
require("rice.lsp")
require("rice.autocmds")
require("rice.keymaps")

vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = function() require("rice.completion") end,
})

-- heavy plugins load right after the first screen is drawn
vim.api.nvim_create_autocmd("UIEnter", {
  once = true,
  callback = function()
    vim.schedule(function() require("rice.late") end)
  end,
})
