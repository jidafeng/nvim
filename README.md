# Neovim Configuration

Minimal Neovim 0.13+ configuration using built-in `vim.pack`, native `vim.lsp.config` / `vim.lsp.enable`, and zero custom plugin loaders.

## Structure

- `init.lua` — Leader keys, single `vim.pack.add()` list, and module requires
- `lua/options.lua` — Editor options and diagnostic settings
- `lua/keymaps.lua` — Core keymaps
- `lua/autocmds.lua` — Core autocommands (yank highlight, last position, Sioyek PDF opener)
- `lua/ui.lua` — `kanso-ink`, `mini.icons`, `slimline`, `snacks.scroll`
- `lua/editor.lua` — `oil`, `mini.pick` + `mini.extra`, `mini.pairs`, `gitsigns`, `flash`, `vim-tmux-navigator`, `render-markdown`, `markdown-preview`
- `lua/lsp.lua` — `nvim-treesitter`, `blink.cmp`, `mason` + `mason-lspconfig` + `nvim-lspconfig`, and `LspAttach` keymaps

## Managing Plugins

- **Add**: append the repo to `vim.pack.add()` in `init.lua` and configure it in `ui.lua`, `editor.lua`, or `lsp.lua`.
- **Remove**: delete its line in `init.lua` + its config block, restart Neovim, and run `:packdel ++all`.
- **Update**: `:packupdate`
- **LSPs & parsers**: `:Mason` for LSP servers, `:TSInstall <lang>` for treesitter parsers.
