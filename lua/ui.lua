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
