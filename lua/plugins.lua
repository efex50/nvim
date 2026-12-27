-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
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
      require("telescope").setup({
        defaults = {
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
}, {
  performance = { rtp = { paths = nvgui_paths } },
})
