-- Saat gösterimi
function _G.clock()
  return os.date("%H:%M")
end

vim.fn.timer_start(1000, function()
  vim.cmd("redrawstatus")
end, { ["repeat"] = -1 })

-- Batarya gösterimi
function _G.battery()
  local base = "/sys/class/power_supply/BAT0/"
  local capacity_f = io.open(base .. "capacity", "r")
  local status_f = io.open(base .. "status", "r")

  if not capacity_f or not status_f then
    return "🔌"
  end

  local percent = tonumber(capacity_f:read("*a"))
  local status = status_f:read("*l")
  capacity_f:close()
  status_f:close()

  local discharging_icons = {
    [0] = "󰁺", [10] = "󰁺", [20] = "󰁻", [30] = "󰁼", [40] = "󰁽",
    [50] = "󰁾", [60] = "󰁿", [70] = "󰂀", [80] = "󰂁", [90] = "󰂂", [100] = "󰁹",
  }

  local charging_icons = {
    [0] = "󰢟", [10] = "󰢜", [20] = "󰂆", [30] = "󰂇", [40] = "󰂈",
    [50] = "󰢝", [60] = "󰂉", [70] = "󰢞", [80] = "󰂊", [90] = "󰂋", [100] = "󰂅",
  }

  local rounded = math.min(math.floor(percent / 10) * 10, 100)
  local icons = status == "Charging" and charging_icons or discharging_icons
  local icon = icons[rounded] or (status == "Charging" and "󰂅" or "󰁺")

  return string.format("%s %d%%", icon, percent)
end

-- WinBar & Statusline
vim.api.nvim_set_hl(0, "WinBarActive", { fg = "#FFD700", bg = "#0f0f0f", bold = true })
vim.opt.winbar = [[%#WinBarActive# %f %h%m%r %= %#Normal#]]
vim.opt.statusline = [[%f %h%m%r %= %l/%L:%c %{v:lua.battery()} | %{v:lua.clock()}]]

-- Terminal temasını devre dışı bırakma / açma
local saved_term_colors = {}
local term_theme_disabled = false
local term_theme_augroup = vim.api.nvim_create_augroup("TermTheme", { clear = true })

local function apply_term_win_plain(win, disable)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].buftype ~= "terminal" then
    return
  end
  vim.wo[win].winhighlight = disable and "Normal:TermPlain,NormalNC:TermPlain" or ""
end

local function set_term_theme(disable)
  if disable and not term_theme_disabled then
    for i = 0, 15 do
      saved_term_colors[i] = vim.g["terminal_color_" .. i]
      vim.g["terminal_color_" .. i] = nil
    end
    vim.api.nvim_set_hl(0, "TermPlain", { fg = "NONE", bg = "NONE" })
    vim.api.nvim_clear_autocmds({ group = term_theme_augroup })
    vim.api.nvim_create_autocmd("TermOpen", {
      group = term_theme_augroup,
      callback = function()
        apply_term_win_plain(vim.api.nvim_get_current_win(), true)
      end,
    })
  elseif not disable and term_theme_disabled then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = saved_term_colors[i]
    end
    vim.api.nvim_clear_autocmds({ group = term_theme_augroup })
  end

  term_theme_disabled = disable
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    apply_term_win_plain(win, disable)
  end
  vim.cmd("redraw!")
  vim.notify("Terminal teması " .. (disable and "devre dışı" or "aktif"), vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("TermThemeOff", function()
  set_term_theme(true)
end, {})

vim.api.nvim_create_user_command("TermThemeOn", function()
  set_term_theme(false)
end, {})

vim.api.nvim_create_user_command("TermThemeToggle", function()
  set_term_theme(not term_theme_disabled)
end, {})

-- Terminal TUI force refresh (PTY resize + SIGWINCH + redraw)
local function term_refresh()
  local win = vim.api.nvim_get_current_win()
  local h = vim.api.nvim_win_get_height(win)
  local w = vim.api.nvim_win_get_width(win)

  vim.api.nvim_win_set_height(win, math.max(1, h - 1))
  if vim.api.nvim_win_get_height(win) ~= h then
    vim.cmd("redraw!")
    vim.defer_fn(function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_height(win, h)
      end
      vim.cmd("redraw!")
    end, 50)
    return
  end

  vim.api.nvim_win_set_width(win, math.max(1, w - 1))
  if vim.api.nvim_win_get_width(win) ~= w then
    vim.cmd("redraw!")
    vim.defer_fn(function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_width(win, w)
      end
      vim.cmd("redraw!")
    end, 50)
    return
  end

  local old_ch = vim.o.cmdheight
  vim.o.cmdheight = old_ch + 1
  vim.cmd("redraw!")
  vim.defer_fn(function()
    vim.o.cmdheight = old_ch
    vim.cmd("redraw!")
  end, 50)
end

vim.api.nvim_create_user_command("TermRefresh", term_refresh, {})

local M = {}

function M.is_term_theme_enabled()
  return not term_theme_disabled
end

function M.toggle_term_theme()
  set_term_theme(not term_theme_disabled)
end

return M
