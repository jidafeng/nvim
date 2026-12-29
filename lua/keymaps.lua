local map = vim.keymap.set

-- Clear search highlight and multicursors on <Esc>
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  return "<Esc>"
end, { expr = true, desc = "Clear hlsearch and multicursors" })

-- Move through wrapped lines naturally
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

-- Window splits & repeatable border-directional resizing (matches tmux: 5-cell steps, 500ms repeat timeout)
map("n", "<leader>-", "<C-w>s", { desc = "Split window below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split window right" })

local resize_timer = vim.uv.new_timer()
local resize_saved = nil
local resize_dirs = { "h", "j", "k", "l" }

local function stop_resize()
  resize_timer:stop()
  if not resize_saved then
    return
  end
  for _, key in ipairs(resize_dirs) do
    local prev = resize_saved[key]
    if prev and not vim.tbl_isempty(prev) then
      vim.fn.mapset("n", false, prev)
    else
      pcall(vim.keymap.del, "n", key)
    end
  end
  resize_saved = nil
end

local function resize_border(dir)
  if dir == "h" or dir == "l" then
    local has_right = vim.fn.winnr("l") ~= vim.fn.winnr()
    local delta = (dir == "l") == has_right and "+5" or "-5"
    vim.cmd("vertical resize " .. delta)
  else
    local has_below = vim.fn.winnr("j") ~= vim.fn.winnr()
    local delta = (dir == "j") == has_below and "+5" or "-5"
    vim.cmd("resize " .. delta)
  end
end

local function start_resize(dir)
  return function()
    resize_border(dir)
    if not resize_saved then
      resize_saved = {}
      for _, key in ipairs(resize_dirs) do
        resize_saved[key] = vim.fn.maparg(key, "n", false, true)
        map("n", key, function()
          resize_border(key)
          resize_timer:start(500, 0, vim.schedule_wrap(stop_resize))
        end, { nowait = true, desc = "Resize split " .. key })
      end
    end
    resize_timer:start(500, 0, vim.schedule_wrap(stop_resize))
  end
end

for _, dir in ipairs(resize_dirs) do
  map("n", "<C-w>" .. dir, start_resize(dir), { desc = "Resize split " .. dir })
end

-- Move lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move selection up" })

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })

-- Better indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

-- System clipboard yank
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank line to system clipboard" })

-- Delete/change into black-hole register so yanks aren't overwritten
map({ "n", "x" }, "d", '"_d', { desc = "Delete without yanking" })
map("n", "D", '"_D', { desc = "Delete to EOL without yanking" })
map({ "n", "x" }, "c", '"_c', { desc = "Change without yanking" })
map("n", "C", '"_C', { desc = "Change to EOL without yanking" })
map({ "n", "x" }, "x", '"_x', { desc = "Delete char without yanking" })
map("x", "p", "P", { desc = "Paste without overwriting register" })

-- Save & quit
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Write file" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<cr>", { desc = "Quit all" })

-- Diagnostics
local function diagnostic_jump(count, severity)
  return function()
    vim.diagnostic.jump({
      count = count * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end

map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]d", diagnostic_jump(1), { desc = "Next diagnostic" })
map("n", "[d", diagnostic_jump(-1), { desc = "Previous diagnostic" })
map("n", "]e", diagnostic_jump(1, "ERROR"), { desc = "Next error" })
map("n", "[e", diagnostic_jump(-1, "ERROR"), { desc = "Previous error" })
map("n", "]w", diagnostic_jump(1, "WARN"), { desc = "Next warning" })
map("n", "[w", diagnostic_jump(-1, "WARN"), { desc = "Previous warning" })

-- Quickfix
map("n", "[q", "<cmd>cprev<cr>", { desc = "Previous quickfix item" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix item" })
map("n", "<leader>xq", function()
  local qf_open = vim.fn.getqflist({ winid = 0 }).winid ~= 0
  vim.cmd(qf_open and "cclose" or "copen")
end, { desc = "Toggle quickfix list" })
