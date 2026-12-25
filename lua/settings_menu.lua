-- NOT: Projeye eklenen her toggle'lanabilir ayar bu menüye (`items` listesine) eklenmelidir.
-- Kısayol: <leader>-  |  Komut: :Settings

local lsp = require("lsp")
local ui = require("ui")

local M = {}

local items = {
  {
    label = "Global LSP",
    is_on = function()
      return lsp.is_enabled()
    end,
    toggle = function()
      lsp.toggle()
    end,
  },
  {
    label = "Terminal Teması",
    is_on = function()
      return ui.is_term_theme_enabled()
    end,
    toggle = function()
      ui.toggle_term_theme()
    end,
  },
}

function M.open()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "settings_menu"

  local width = 44
  local height = #items + 2
  local row = math.floor((vim.o.lines - height) / 2) - 1
  local col = math.floor((vim.o.columns - width) / 2)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(0, row),
    col = math.max(0, col),
    style = "minimal",
    border = "rounded",
    title = " Ayarlar ",
    title_pos = "center",
    footer = " <CR>/<Space>: değiştir | q/<Esc>: kapat ",
    footer_pos = "center",
  })

  vim.wo[win].cursorline = true

  local function render()
    local lines = { "" }
    for _, item in ipairs(items) do
      local state = item.is_on() and "[ON] " or "[OFF]"
      table.insert(lines, string.format("  %s  %s", state, item.label))
    end
    table.insert(lines, "")

    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
  end

  local function clamp_cursor()
    local cur = vim.api.nvim_win_get_cursor(win)[1]
    local min_line, max_line = 2, #items + 1
    if cur < min_line then
      vim.api.nvim_win_set_cursor(win, { min_line, 0 })
    elseif cur > max_line then
      vim.api.nvim_win_set_cursor(win, { max_line, 0 })
    end
  end

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  local function toggle_current()
    local idx = vim.api.nvim_win_get_cursor(win)[1] - 1
    local item = items[idx]
    if not item then
      return
    end
    item.toggle()
    if vim.api.nvim_buf_is_valid(buf) then
      render()
      clamp_cursor()
    end
  end

  render()
  vim.api.nvim_win_set_cursor(win, { 2, 0 })

  vim.api.nvim_create_autocmd("CursorMoved", {
    buffer = buf,
    callback = clamp_cursor,
  })

  local bopts = { buffer = buf, silent = true, nowait = true }
  vim.keymap.set("n", "<CR>", toggle_current, bopts)
  vim.keymap.set("n", "<Space>", toggle_current, bopts)
  vim.keymap.set("n", "q", close, bopts)
  vim.keymap.set("n", "<Esc>", close, bopts)
end

vim.api.nvim_create_user_command("Settings", M.open, {})

return M
