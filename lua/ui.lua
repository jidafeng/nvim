-- Colorscheme
vim.opt.background = "dark"
vim.cmd.colorscheme("oxocarbon")

for _, group in ipairs({
  "Normal", "NormalNC", "EndOfBuffer",
  "SignColumn", "FoldColumn", "LineNr", "CursorLineNr", "WinSeparator",
  "StatusLine", "StatusLineNC",
}) do
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  hl.bg, hl.ctermbg = nil, nil
  vim.api.nvim_set_hl(0, group, hl)
end

-- Icons
require("mini.icons").setup()

-- Statusline
local function markdown_preview_status()
  if vim.g.mkdp_clients_active == 1 then
    return " ● Preview "
  end
  if vim.fn.exists("*mkdp#rpc#get_server_status") == 1 and vim.fn["mkdp#rpc#get_server_status"]() == 1 then
    return " ○ Preview "
  end
  return ""
end

require("slimline").setup({
  style = "fg",
  spaces = {
    components = "",
    left = "",
    right = "",
  },
  components = {
    left = { "mode", "path", "git" },
    center = {},
    right = { markdown_preview_status, "diagnostics", "filetype_lsp", "progress" },
  },
  configs = {
    git = { trunc_width = 0 },
    diagnostics = { trunc_width = 0 },
    filetype_lsp = { trunc_width = 0 },
  },
})

-- Smooth scrolling only (all other snacks modules remain disabled)
require("snacks").setup({
  scroll = { enabled = true },
})
