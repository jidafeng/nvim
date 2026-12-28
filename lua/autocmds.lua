local augroup = function(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- Highlight yanked text briefly
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Equalize splits when terminal is resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Restore cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(event)
    local exclude = { gitcommit = true, gitrebase = true }
    local buf = event.buf
    if exclude[vim.bo[buf].filetype] or vim.b[buf].user_last_loc then
      return
    end
    vim.b[buf].user_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close utility buffers with q
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "checkhealth", "help", "lspinfo", "man", "qf", "query" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true, desc = "Close window" })
  end,
})

-- Auto-create parent directories on save
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Wrap lines at word boundaries in prose filetypes (and restore nowrap for other files in the same window)
local wrap_ft = { markdown = true, typst = true }
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = augroup("prose_wrap"),
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end
    local should_wrap = wrap_ft[vim.bo[event.buf].filetype] == true
    vim.wo.wrap = should_wrap
    vim.wo.linebreak = should_wrap
  end,
})

-- Open PDF files in Sioyek instead of reading binary into a buffer
vim.api.nvim_create_autocmd("BufReadCmd", {
  group = augroup("open_pdf_in_sioyek"),
  pattern = "*.pdf",
  desc = "Open PDF files in Sioyek",
  callback = function(event)
    local path = vim.fn.fnamemodify(event.match, ":p")
    vim.system({ "open", "-a", "sioyek", path }, { detach = true })

    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(event.buf) then
        vim.api.nvim_buf_delete(event.buf, { force = true })
      end
    end)
  end,
})
