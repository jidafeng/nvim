vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Disable netrw (oil.nvim handles directories)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Set before vim-tmux-navigator's plugin script is sourced
vim.g.tmux_navigator_no_mappings = 1
vim.g.tmux_navigator_no_wrap = 1

-- Core settings
require("options")
require("keymaps")
require("autocmds")

-- Update treesitter parsers automatically when nvim-treesitter installs or updates
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user_pack_hooks", { clear = true }),
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and (ev.data.kind == "install" or ev.data.kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

-- Plugins (managed by Neovim's built-in vim.pack)
local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.pack.add({
  gh("webhooked/kanso.nvim"),
  gh("nvim-mini/mini.icons"),
  gh("nvim-lualine/lualine.nvim"),
  gh("folke/snacks.nvim"),

  gh("stevearc/oil.nvim"),
  gh("nvim-mini/mini.pick"),
  gh("nvim-mini/mini.extra"),
  gh("nvim-mini/mini.pairs"),
  gh("lewis6991/gitsigns.nvim"),
  gh("folke/flash.nvim"),
  gh("christoomey/vim-tmux-navigator"),

  gh("nvim-treesitter/nvim-treesitter"),
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("mason-org/mason.nvim"),
  gh("mason-org/mason-lspconfig.nvim"),
  gh("neovim/nvim-lspconfig"),
}, { confirm = false })

-- Plugin setup
require("ui")
require("editor")
require("lsp")
