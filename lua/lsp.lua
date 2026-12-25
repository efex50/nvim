local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Rust
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      checkOnSave = true,
    },
  },
})

-- Python
vim.lsp.config("pyright", {})

-- JavaScript / TypeScript
vim.lsp.config("ts_ls", {
  filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact" },
})

-- Lua
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
})

-- C / C++
vim.lsp.config("clangd", {
  cmd = { "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { "compile_commands.json", "compile_flags.txt", ".git" },
})

local servers = {
  "rust_analyzer",
  "pyright",
  "ts_ls",
  "lua_ls",
  "clangd",
}

local lsp_enabled = false

local function set_lsp(enable, name)
  local targets = (name and name ~= "") and { name } or servers
  vim.lsp.enable(targets, enable)
  if not name or name == "" then
    lsp_enabled = enable
  end
  vim.notify(
    string.format("LSP %s: %s", enable and "açıldı" or "kapatıldı", table.concat(targets, ", ")),
    vim.log.levels.INFO
  )
end

local function complete_servers(lead)
  return vim.tbl_filter(function(s)
    return vim.startswith(s, lead)
  end, servers)
end

local M = {}

function M.is_enabled()
  return lsp_enabled
end

function M.set(enable, name)
  set_lsp(enable, name)
end

function M.toggle()
  set_lsp(not lsp_enabled)
end

vim.api.nvim_create_user_command("LspOn", function(opts)
  set_lsp(true, opts.args)
end, { nargs = "?", complete = complete_servers })

vim.api.nvim_create_user_command("LspOff", function(opts)
  set_lsp(false, opts.args)
end, { nargs = "?", complete = complete_servers })

vim.api.nvim_create_user_command("LspToggle", function()
  M.toggle()
end, {})

return M
