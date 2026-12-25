# nvim

Kişisel Neovim yapılandırması.

## Kurulum

```sh
git clone https://github.com/efex50/nvim ~/.config/nvim
nvim
```

`lazy.nvim` ilk açılışta otomatik olarak kurulur ve eklentileri indirir.

## Ayarlar Menüsü

`<leader>-` (veya `:Settings`) ile açılan ayarlar menüsü ([lua/settings_menu.lua](lua/settings_menu.lua)) üzerinden açılıp kapatılabilen ayarlar yönetilir.

> **Not:** Projeye eklenen herhangi bir toggle'lanabilir ayar `lua/settings_menu.lua` içindeki `items` listesine eklenmelidir.
