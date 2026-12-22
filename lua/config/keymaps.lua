-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

vim.keymap.set("n", "<Esc>", function()
  vim.cmd("noh")
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  if LazyVim and LazyVim.cmp and LazyVim.cmp.actions and LazyVim.cmp.actions.snippet_stop then
    LazyVim.cmp.actions.snippet_stop()
  end
  return "<Esc>"
end, { expr = true, desc = "Escape, Clear hlsearch and Multicursors" })

vim.keymap.set("n", "<leader>ur", function()
  vim.cmd("nohlsearch")
  vim.cmd("diffupdate")
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  vim.cmd("normal! \x0c")
end, { desc = "Redraw / Clear hlsearch / Diff Update / Clear Multicursors" })
