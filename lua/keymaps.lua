local map = vim.keymap.set
local opts = { noremap = true, silent = true }

map("n", "<Space>", "", opts)
vim.g.mapleader = " "

-- Dosya / buffer
map("n", "<leader>w", ":w<CR>", opts)
map("n", "<leader>q", ":q<CR>", opts)
map("n", "<leader>d", ":bd<CR>", opts)

-- Shpool detach
map("n", "<leader>D", ":Det<CR>", opts)

-- Sekmeler
map("n", "<leader>l", ":tabnext<CR>", opts)
map("n", "<leader>h", ":tabprevious<CR>", opts)
map("n", "<leader>T", ":tabnew<CR>", opts)
map("n", "<leader>c", ":ClearTab<CR>", opts)

-- Hareket / Türkçe klavye
map("n", "e", "el", opts)
map("n", "ı", "i", opts)

-- Dosya gezgini & buffer seçici
map("n", "<BS>", function()
  require("telescope").extensions.file_browser.file_browser({
    path = vim.fn.expand("%:p:h"),
    select_buffer = true,
    grouped = true,
    hidden = true,
    respect_gitignore = false,
  })
end, { desc = "File Browser like netrw" })

map("n", "<leader><BS>", function()
  require("telescope.builtin").buffers()
end, { desc = "Telescope buffers" })

-- Ayarlar menüsü
map("n", "<leader>-", function()
  require("settings_menu").open()
end, opts)

-- Terminal
map("n", "<leader>t", ":split term://$SHELL<CR>", opts)
map("t", "<Esc><Esc>", "<C-\\><C-n>", opts)
map({ "n", "t" }, "<M-r>", "<Cmd>TermRefresh<CR>", opts)
