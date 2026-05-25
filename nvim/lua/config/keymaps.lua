local map = vim.keymap.set
local keycode = vim.keycode or function(keys)
  return vim.api.nvim_replace_termcodes(keys, true, true, true)
end

local copy_up_keys = {
  "<M-S-Up>",
  "<A-S-Up>",
  keycode("<M-S-Up>"),
  keycode("<A-S-Up>"),
  "\27[1;4A",
  "\27[1;10A",
  "\27O1;4A",
  "\27O1;10A",
}

local copy_down_keys = {
  "<M-S-Down>",
  "<A-S-Down>",
  keycode("<M-S-Down>"),
  keycode("<A-S-Down>"),
  "\27[1;4B",
  "\27[1;10B",
  "\27O1;4B",
  "\27O1;10B",
}

for _, key in ipairs(copy_up_keys) do
  map("n", key, "yyP", { desc = "Copy line up" })
  map("x", key, ":t '<-1<CR>gv", { desc = "Copy selection up", silent = true })
end

for _, key in ipairs(copy_down_keys) do
  map("n", key, "yyp", { desc = "Copy line down" })
  map("x", key, ":t '><CR>gv", { desc = "Copy selection down", silent = true })
end

map("n", "<A-k>", ":move .-2<CR>==", { desc = "Move line up", silent = true })
map("n", "<A-j>", ":move .+1<CR>==", { desc = "Move line down", silent = true })
map("x", "<A-k>", ":move '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })
map("x", "<A-j>", ":move '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
