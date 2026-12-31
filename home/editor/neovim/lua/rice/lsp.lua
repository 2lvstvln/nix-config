local util = require("rice.util")

vim.diagnostic.config({
  virtual_text = { prefix = "●", spacing = 2 },
  severity_sort = true,
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "✘",
      [vim.diagnostic.severity.WARN] = "▲",
      [vim.diagnostic.severity.HINT] = "⚑",
      [vim.diagnostic.severity.INFO] = "»",
    },
  },
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--background-index-priority=low",
    "-j=2",
    "--pch-storage=disk",
    "--malloc-trim",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=Google",
    -- nixos: let clangd ask the real compiler so stdlib headers are found
    "--query-driver=/nix/store/*/bin/*,/run/current-system/sw/bin/*",
  },
  init_options = {
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
  capabilities = vim.tbl_deep_extend("force", capabilities, {
    offsetEncoding = { "utf-16" },
  }),
})
require("clangd_extensions").setup({})

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      procMacro = { enable = true },
      cachePriming = { numThreads = 2 },
      lru = { capacity = 64 },
    },
  },
})

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      gofumpt = true,
      staticcheck = true,
      usePlaceholders = true,
      analyses = { unusedparams = true, shadow = true },
      hints = {
        parameterNames = true,
        assignVariableTypes = true,
        compositeLiteralFields = true,
        rangeVariableTypes = true,
      },
    },
  },
})

vim.lsp.config("pyright", {
  settings = {
    pyright = { disableOrganizeImports = true },
    python = {
      analysis = { typeCheckingMode = "basic", autoImportCompletions = true },
    },
  },
})

vim.lsp.config("ruff", {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

local ts_hints = {
  includeInlayParameterNameHints = "literals",
  includeInlayFunctionParameterTypeHints = true,
  includeInlayFunctionLikeReturnTypeHints = true,
}
vim.lsp.config("ts_ls", {
  settings = {
    typescript = { inlayHints = ts_hints },
    javascript = { inlayHints = ts_hints },
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
      hint = { enable = true },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.config("hls", {
  settings = { haskell = { formattingProvider = "ormolu" } },
})

vim.lsp.config("elixirls", { cmd = { "elixir-ls" } })

-- the schema catalog is large, build it only when a json/yaml server starts
vim.lsp.config("jsonls", {
  settings = { json = { validate = { enable = true } } },
  before_init = function(_, config)
    config.settings.json.schemas = require("schemastore").json.schemas()
  end,
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = { schemaStore = { enable = false, url = "" } },
  },
  before_init = function(_, config)
    config.settings.yaml.schemas = require("schemastore").yaml.schemas()
  end,
})

-- server = binary. only the installed ones start, so this follows vars.languages
-- and also picks up servers that a project devshell brings in
local servers = {
  clangd = "clangd",
  cmake = "cmake-language-server",
  rust_analyzer = "rust-analyzer",
  gopls = "gopls",
  zls = "zls",
  ts_ls = "typescript-language-server",
  eslint = "vscode-eslint-language-server",
  html = "vscode-html-language-server",
  cssls = "vscode-css-language-server",
  jsonls = "vscode-json-language-server",
  tailwindcss = "tailwindcss-language-server",
  pyright = "pyright-langserver",
  ruff = "ruff",
  lua_ls = "lua-language-server",
  ruby_lsp = "ruby-lsp",
  phpactor = "phpactor",
  jdtls = "jdtls",
  kotlin_language_server = "kotlin-language-server",
  clojure_lsp = "clojure-lsp",
  csharp_ls = "csharp-ls",
  hls = "haskell-language-server-wrapper",
  ocamllsp = "ocamllsp",
  elixirls = "elixir-ls",
  dartls = "dart",
  nim_langserver = "nimlangserver",
  nixd = "nixd",
  bashls = "bash-language-server",
  yamlls = "yaml-language-server",
  taplo = "taplo",
  marksman = "marksman",
  dockerls = "docker-langserver",
}
for name, bin in pairs(servers) do
  if vim.fn.executable(bin) == 1 then vim.lsp.enable(name) end
end

local function switch_source_header(bufnr)
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })[1]
  if not client then return end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  client:request("textDocument/switchSourceHeader", params, function(err, result)
    if err or not result then
      vim.notify("No matching header/source", vim.log.levels.WARN)
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local buf = ev.buf
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end
    local tb = setmetatable({}, { __index = function(_, k) return util.tb(k) end })

    map("K", vim.lsp.buf.hover, "Hover")
    map("gd", vim.lsp.buf.definition, "Definition")
    map("gD", vim.lsp.buf.declaration, "Declaration")
    map("gi", vim.lsp.buf.implementation, "Implementation")
    map("gy", vim.lsp.buf.type_definition, "Type definition")
    map("gr", tb.lsp_references, "References")
    map("<leader>rn", vim.lsp.buf.rename, "Rename")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
    map("<leader>cs", tb.lsp_document_symbols, "Document symbols")
    map("<leader>cS", tb.lsp_dynamic_workspace_symbols, "Workspace symbols")

    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
      map("<leader>ci", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
      end, "Toggle inlay hints")
    end

    if client and client.name == "clangd" then
      map("<leader>ch", function() switch_source_header(buf) end, "Header <-> source")
    end
  end,
})
