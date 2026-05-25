local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local xcodepath = vim.fn.stdpath("data") .. "/lazy/vim-colors-xcode"
local uv = vim.uv or vim.loop

local function transparent_background()
  local groups = {
    "Normal",
    "NormalFloat",
    "FloatBorder",
    "SignColumn",
    "LineNr",
    "CursorLineNr",
    "EndOfBuffer",
  }

  for _, group in ipairs(groups) do
    vim.api.nvim_set_hl(0, group, { bg = "NONE" })
  end
end

local function apply_xcode_theme()
  local ok, err = pcall(vim.cmd.colorscheme, "xcodedark")

  if not ok then
    vim.api.nvim_err_writeln("Failed to load xcodedark colorscheme:\n" .. err)
    return
  end

  transparent_background()
end

if not uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })

  if vim.v.shell_error ~= 0 then
    vim.api.nvim_err_writeln("Failed to install lazy.nvim:\n" .. output)
    return
  end
end

vim.opt.rtp:prepend(lazypath)

if uv.fs_stat(xcodepath) then
  vim.opt.rtp:prepend(xcodepath)
end

local ok, lazy = pcall(require, "lazy")

if not ok then
  vim.api.nvim_err_writeln("Failed to load lazy.nvim")
  apply_xcode_theme()
  return
end

local setup_ok, setup_err = pcall(lazy.setup, {
  {
    "arzg/vim-colors-xcode",
    lazy = false,
    priority = 1000,
    config = function()
      apply_xcode_theme()
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = transparent_background,
      })
    end,
  },
}, {
  install = {
    colorscheme = { "xcodedark" },
  },
  checker = {
    enabled = true,
    notify = false,
  },
})

if not setup_ok then
  vim.api.nvim_err_writeln("Failed to initialize lazy.nvim:\n" .. setup_err)
  apply_xcode_theme()
end
