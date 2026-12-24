-- Colorscheme
vim.cmd.colorscheme("kanso-ink")

-- Icons (also mocks nvim-web-devicons for lualine/oil)
local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons()

-- Statusline
require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    component_separators = { left = "│", right = "│" },
    section_separators = { left = "", right = "" },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- Smooth scrolling only (all other snacks modules remain disabled)
require("snacks").setup({
  scroll = { enabled = true },
})
