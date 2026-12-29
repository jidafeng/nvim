local map = vim.keymap.set

-- Oil (file explorer)
require("oil").setup({
  keymaps = {
    ["q"] = { "actions.close", mode = "n" },
  },
})
map("n", "<leader>e", "<cmd>Oil<cr>", { desc = "Open Oil" })

-- mini.pick + mini.extra (fuzzy finder & vim.ui.select)
local pick = require("mini.pick")
local extra = require("mini.extra")
pick.setup()
extra.setup()
vim.ui.select = pick.ui_select

map("n", "<leader>f", function() pick.builtin.files() end, { desc = "Find files" })
map("n", "<leader>/", function() pick.builtin.grep_live({ method = "plain" }) end, { desc = "Live grep" })
map("n", "<leader>,", function() pick.builtin.buffers() end, { desc = "Buffers" })
map("n", "<leader>?", function() pick.builtin.help() end, { desc = "Help tags" })
map("n", "<leader>d", function() extra.pickers.diagnostic() end, { desc = "Diagnostics" })
map("n", "<leader>s", function() extra.pickers.lsp({ scope = "document_symbol" }) end, { desc = "Document symbols" })
map("n", "<leader>r", function() pick.builtin.resume() end, { desc = "Resume last picker" })

-- Gitsigns
require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  on_attach = function(buf)
    local gs = require("gitsigns")
    local bmap = function(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    bmap("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
    bmap("n", "[h", function() gs.nav_hunk("prev") end, "Previous hunk")
    bmap("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
    bmap("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
    bmap("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
    bmap("n", "<leader>hu", gs.undo_stage_hunk, "Undo stage hunk")
    bmap("n", "<leader>hp", gs.preview_hunk_inline, "Preview hunk")
    bmap("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
    bmap("n", "<leader>hd", gs.diffthis, "Diff this")
  end,
})

-- Neogit (Magit-style Git UI)
require("neogit").setup({
  graph_style = "unicode",
  disable_line_numbers = true,
  disable_relative_line_numbers = true,
  integrations = { mini_pick = true, codediff = true },
})
map("n", "<leader>g", "<cmd>Neogit<cr>", { desc = "Neogit" })

-- Codediff (live diff viewer & Neogit diff integration)
require("codediff").setup({
  diff = {
    cycle_hunks_across_files = true,
  },
  explorer = {
    open_on_empty = true,
    auto_open_on_cursor = true,
    line_stats = { enabled = true },
  },
})

-- Flash (jump motions)
local flash = require("flash")
flash.setup({})
map({ "n", "x", "o" }, "s", function() flash.jump() end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function() flash.treesitter() end, { desc = "Flash Treesitter" })
map("o", "r", function() flash.remote() end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function() flash.treesitter_search() end, { desc = "Treesitter Search" })
map("c", "<C-s>", function() flash.toggle() end, { desc = "Toggle Flash Search" })

-- Tmux / split navigation
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Focus left split or tmux pane" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Focus lower split or tmux pane" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Focus upper split or tmux pane" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Focus right split or tmux pane" })

-- Markdown in-buffer rendering & browser preview toggle
require("render-markdown").setup({})
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_preview", { clear = true }),
  pattern = "markdown",
  callback = function(event)
    map("n", "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", { buffer = event.buf, desc = "Toggle Markdown preview" })
  end,
})
