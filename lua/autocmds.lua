-- Shpool detach komutu
vim.api.nvim_create_user_command("Det", function()
  vim.fn.system("shpool detach $SHPOOL_SESSION_NAME")
  if vim.v.shell_error ~= 0 then
    print("Zaten bir havuza bağlı değil")
  end
end, {})

-- Aktif sekmeyi temizle
vim.api.nvim_create_user_command("ClearTab", function()
  vim.cmd("only")
  vim.cmd("enew")
end, {})

-- Insert moda geçince cursor 1 sağa
vim.api.nvim_create_autocmd("InsertEnter", {
  callback = function()
    vim.cmd("normal! l")
  end,
})

-- İmleç sabit kalınca diagnostikleri göster
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, {
      focus = false,
      severity_sort = true,
    })
  end,
})

-- Dosya veya dizin argümanıyla açılınca o dizine geç
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 0 then
      return
    end
    local arg = vim.fn.argv(0)
    local dir = vim.fn.isdirectory(arg) == 1 and arg or vim.fn.fnamemodify(arg, ":p:h")
    if vim.fn.isdirectory(dir) == 1 then
      pcall(vim.cmd.cd, dir)
    end
  end,
})
