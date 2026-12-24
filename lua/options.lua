local o = vim.o

-- Line numbers
o.number = true
o.relativenumber = true

-- Indentation
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.shiftround = true
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true

-- Splits
o.splitbelow = true
o.splitright = true
o.splitkeep = "screen"

-- Appearance
o.termguicolors = true
o.signcolumn = "yes"
o.cursorline = true
o.wrap = false
o.scrolloff = 4
o.sidescrolloff = 8
o.showmode = false
o.laststatus = 3
o.pumheight = 10
o.winborder = "rounded"

-- Editing & persistence
o.mouse = "a"
o.clipboard = "unnamedplus"
o.confirm = true
o.undofile = true
o.undolevels = 10000
o.swapfile = false
o.updatetime = 200
o.timeoutlen = 300
o.completeopt = "menu,menuone,noselect"

-- Folds open by default
o.foldlevel = 99
o.foldlevelstart = 99

-- Diagnostics
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = "●",
  },
  float = {
    border = "rounded",
    source = "if_many",
  },
})
