vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.xcodedark_emph_funcs = 1
vim.g.xcodedark_emph_idents = 1

vim.opt.number = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.undofile = true
vim.opt.updatetime = 250

vim.cmd.syntax("enable")
vim.cmd.filetype({ args = { "plugin", "indent", "on" } })

vim.api.nvim_create_user_command("DotfilesInfo", function()
  print("config: " .. vim.fn.expand("$MYVIMRC"))
  print("theme: " .. (vim.g.colors_name or "none"))
  print("appname: " .. (vim.env.NVIM_APPNAME or "unset"))
  print("xdg_config_home: " .. (vim.env.XDG_CONFIG_HOME or "unset"))
end, {})

vim.api.nvim_create_user_command("KeyInfo", function()
  print("press one key...")
  local key = vim.fn.getcharstr()
  local bytes = {}

  for i = 1, #key do
    bytes[#bytes + 1] = string.format("0x%02X", string.byte(key, i))
  end

  print("key: " .. vim.inspect(key))
  print("bytes: " .. table.concat(bytes, " "))
end, {})
