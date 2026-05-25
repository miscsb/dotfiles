local M = {}

local colors = {
  { 209, 107, 165 },
  { 134, 168, 231 },
  { 95, 251, 241 },
}

local group_prefix = "DotfilesStatusline"
local group_count = 32

local mode_labels = {
  n = "NORMAL",
  no = "OP-PENDING",
  nov = "OP-PENDING",
  noV = "OP-PENDING",
  ["no\22"] = "OP-PENDING",
  niI = "NORMAL",
  niR = "NORMAL",
  niV = "NORMAL",
  nt = "NORMAL",
  v = "VISUAL",
  vs = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  s = "SELECT",
  S = "S-LINE",
  ["\19"] = "S-BLOCK",
  i = "INSERT",
  ic = "INSERT",
  ix = "INSERT",
  R = "REPLACE",
  Rc = "REPLACE",
  Rx = "REPLACE",
  Rv = "V-REPLACE",
  Rvc = "V-REPLACE",
  Rvx = "V-REPLACE",
  c = "COMMAND",
  cv = "EX",
  r = "PROMPT",
  rm = "MORE",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  t = "TERMINAL",
}

local function lerp(start_value, end_value, amount)
  return math.floor(start_value + (end_value - start_value) * amount + 0.5)
end

local function gradient_color(index, max)
  if max <= 1 then
    return colors[1]
  end

  local scaled = (index - 1) / (max - 1) * (#colors - 1)
  local left = math.floor(scaled) + 1
  local right = math.min(left + 1, #colors)
  local amount = scaled - math.floor(scaled)

  return {
    lerp(colors[left][1], colors[right][1], amount),
    lerp(colors[left][2], colors[right][2], amount),
    lerp(colors[left][3], colors[right][3], amount),
  }
end

local function hex(color)
  return string.format("#%02x%02x%02x", color[1], color[2], color[3])
end

local function status_escape(value)
  return value:gsub("%%", "%%%%")
end

local function text_width(value)
  return vim.fn.strdisplaywidth(value)
end

function M.apply_highlights()
  for index = 1, group_count do
    local color = gradient_color(index, group_count)
    local fg = index > group_count * 0.72 and "#1f2430" or "#ffffff"

    vim.api.nvim_set_hl(0, group_prefix .. index, {
      fg = fg,
      bg = hex(color),
      bold = true,
    })
  end
end

local function highlight_for_column(column, width)
  local index = 1

  if width > 1 then
    index = math.floor((column - 1) / (width - 1) * (group_count - 1)) + 1
  end

  return "%#" .. group_prefix .. index .. "#"
end

local function render(text, start_column, width)
  local parts = {}

  for offset = 1, #text do
    local char = text:sub(offset, offset)
    parts[#parts + 1] = highlight_for_column(start_column + offset - 1, width) .. status_escape(char)
  end

  return table.concat(parts)
end

function M.gradient()
  local width = vim.api.nvim_win_get_width(0)
  local mode = mode_labels[vim.api.nvim_get_mode().mode] or vim.api.nvim_get_mode().mode:upper()
  local filename = vim.fn.expand("%:t")
  local filetype = vim.bo.filetype ~= "" and vim.bo.filetype or "plain"
  local modified = vim.bo.modified and " +" or ""

  if filename == "" then
    filename = "[No Name]"
  end

  local left = " " .. mode .. " "
  local center = " " .. filename .. modified .. " "
  local right = " " .. filetype .. " " .. vim.fn.line(".") .. ":" .. vim.fn.col(".") .. " "

  local left_width = text_width(left)
  local center_width = text_width(center)
  local right_width = text_width(right)
  local center_start = math.max(left_width + 1, math.floor((width - center_width) / 2) + 1)
  local right_start = math.max(center_start + center_width, width - right_width + 1)

  local chunks = {}
  chunks[#chunks + 1] = render(left, 1, width)

  local column = left_width + 1
  while column < center_start do
    chunks[#chunks + 1] = highlight_for_column(column, width) .. " "
    column = column + 1
  end

  chunks[#chunks + 1] = render(center, center_start, width)
  column = center_start + center_width

  while column < right_start do
    chunks[#chunks + 1] = highlight_for_column(column, width) .. " "
    column = column + 1
  end

  chunks[#chunks + 1] = render(right, right_start, width)

  return table.concat(chunks)
end

function M.setup()
  M.apply_highlights()

  vim.opt.laststatus = 3
  vim.opt.showmode = false
  vim.opt.statusline = "%!v:lua.require'config.statusline'.gradient()"

  vim.api.nvim_create_autocmd("ColorScheme", {
    callback = M.apply_highlights,
  })
end

M.setup()

return M
