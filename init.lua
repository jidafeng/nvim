vim.g.mapleader = " "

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

-- Run build/update hooks when vim.pack installs or updates plugins
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user_pack_hooks", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    elseif name == "markdown-preview.nvim" and (kind == "install" or kind == "update") then
      vim.system({ "npm", "install" }, { cwd = ev.data.path .. "/app" }):wait()
    end
  end,
})

-- Plugins (managed by Neovim's built-in vim.pack)
local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.pack.add({
  gh("nyoom-engineering/oxocarbon.nvim"),
  gh("nvim-mini/mini.icons"),
  gh("sschleemilch/slimline.nvim"),
  gh("folke/snacks.nvim"),

  gh("stevearc/oil.nvim"),
  gh("nvim-mini/mini.pick"),
  gh("nvim-mini/mini.extra"),
  gh("lewis6991/gitsigns.nvim"),
  gh("nvim-lua/plenary.nvim"),
  gh("NeogitOrg/neogit"),
  gh("esmuellert/codediff.nvim"),
  gh("folke/flash.nvim"),
  gh("christoomey/vim-tmux-navigator"),
  gh("MeanderingProgrammer/render-markdown.nvim"),
  gh("iamcco/markdown-preview.nvim"),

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
