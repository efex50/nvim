-- Masaüstü olmayan makinede (SSH, shpool) pano: kopyalama OSC 52 ile dış terminale gider ve burada da
-- saklanır. Yapıştırma saklanan son kopyayı kullanır; terminale okuma sorgusu göndermez, çünkü çoğu
-- terminal cevap vermez ve nvim bekler. Dış bilgisayarın panosundan yapıştırmak için: Ctrl+Shift+V.
if vim.fn.has("linux") == 0 or vim.env.WAYLAND_DISPLAY or vim.env.DISPLAY then
  return
end

-- nvgui içinde panoyu nvgui sağlar (uzak pencerede de); OSC 52 orada bir yere ulaşmaz.
if #vim.api.nvim_get_runtime_file("lua/nvgui/init.lua", false) > 0 then
  return
end

local osc52 = require("vim.ui.clipboard.osc52")
local cache = { ["+"] = { { "" }, "v" }, ["*"] = { { "" }, "v" } }

local function copy(reg)
  local send = osc52.copy(reg)
  return function(lines, regtype)
    cache[reg] = { lines, regtype }
    send(lines, regtype)
  end
end

local function paste(reg)
  return function()
    return cache[reg]
  end
end

vim.g.clipboard = {
  name = "OSC 52 kopyalama, yerel yapıştırma",
  copy = { ["+"] = copy("+"), ["*"] = copy("*") },
  paste = { ["+"] = paste("+"), ["*"] = paste("*") },
}
