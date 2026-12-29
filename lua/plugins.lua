-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("lazy.nvim indirilemedi, nvim'i yeniden açınca tekrar denenir:\n" .. out, 0)
  end
end
vim.opt.rtp:prepend(lazypath)

-- nvgui kendi Lua dizinini bu dosyadan önce rtp'ye ekler; lazy.nvim rtp'yi
-- sıfırladığı için dizini koru (yoksa Telescope resim/PDF önizlemesi yüklenmez).
local nvgui_paths = vim.tbl_map(function(file)
  return vim.fn.fnamemodify(file, ":h:h:h")
end, vim.api.nvim_get_runtime_file("lua/nvgui/init.lua", false))

require("lazy").setup({
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function()
      vim.cmd("colorscheme gruvbox")
    end,
  },
  { "williamboman/mason.nvim", opts = {} },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },
  { "neovim/nvim-lspconfig" },
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<S-k>"] = cmp.mapping.scroll_docs(-4),
          ["<S-j>"] = cmp.mapping.scroll_docs(4),
        }),
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        },
      })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-file-browser.nvim",
    },
    config = function()
      -- Video ve müzik metin olarak açılmasın: nvgui penceresinde <CR> oynatır.
      local function open_entry(prompt_bufnr)
        local actions = require("telescope.actions")
        local entry = require("telescope.actions.state").get_selected_entry()
        local path = entry and (entry.path or entry.filename)
        local ok, nvgui = pcall(require, "nvgui")
        if ok and nvgui.is_attached() and type(path) == "string" then
          local kind = require("nvgui.open").kind(path)
          if kind == "video" or kind == "music" then
            actions.close(prompt_bufnr)
            nvgui.open(path)
            return
          end
        end
        actions.select_default(prompt_bufnr)
      end

      require("telescope").setup({
        defaults = {
          mappings = {
            i = { ["<CR>"] = open_entry },
            n = { ["<CR>"] = open_entry },
          },
          sorting_strategy = "ascending",
          layout_config = {
            prompt_position = "top",
          },
        },
        extensions = {
          file_browser = {
            hijack_netrw = true,
            hidden = true,
            grouped = true,
            respect_gitignore = false,
            add_dirs = true,
            dir_icon = "",
          },
        },
      })
      require("telescope").load_extension("file_browser")

      local function load_nvgui_ext()
        if pcall(require, "nvgui") then
          pcall(require("telescope").load_extension, "nvgui")
        end
      end
      load_nvgui_ext()
      vim.api.nvim_create_autocmd("UIEnter", {
        callback = function()
          vim.schedule(load_nvgui_ext)
        end,
      })
    end,
  },
  { "efex50/termmouse.nvim", opts = {} },
  { "efex50/ytmusic.nvim", cmd = "YTMusic", opts = {} },
}, {
  performance = { rtp = { paths = nvgui_paths } },
})
