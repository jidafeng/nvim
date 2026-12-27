local map = vim.keymap.set

-- Treesitter (auto-start highlighting and folding whenever a parser is installed)
require("nvim-treesitter").setup()
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function(event)
    if pcall(vim.treesitter.start, event.buf) then
      vim.wo[0][0].foldmethod = "expr"
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    end
  end,
})

-- Completion (blink.cmp)
local blink = require("blink.cmp")
blink.setup({
  keymap = {
    preset = "default",
    ["<C-space>"] = false,
    ["<M-space>"] = { "show", "show_documentation", "hide_documentation" },
  },
  sources = { default = { "lsp", "path" } },
  completion = {
    ghost_text = { enabled = false },
    list = { selection = { preselect = true, auto_insert = false } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
  },
})

-- LSP capabilities & server settings (merged with nvim-lspconfig's lsp/<server>.lua)
vim.lsp.config("*", {
  capabilities = blink.get_lsp_capabilities(),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
    },
  },
})

vim.lsp.config("tinymist", {
  settings = {
    exportPdf = "onType",
  },
})

-- Mason installs LSP binaries; mason-lspconfig auto-enables every installed server
require("mason").setup()
require("mason-lspconfig").setup({ automatic_enable = true })

map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })

-- Buffer-local LSP keymaps on attach
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(event)
    local buf = event.buf
    local bmap = function(mode, lhs, rhs, desc, extra_opts)
      local opts = vim.tbl_extend("force", { buffer = buf, desc = desc }, extra_opts or {})
      map(mode, lhs, rhs, opts)
    end

    bmap("n", "gd", vim.lsp.buf.definition, "Goto definition")
    bmap("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
    bmap("n", "gr", vim.lsp.buf.references, "References", { nowait = true })
    bmap("n", "gI", vim.lsp.buf.implementation, "Goto implementation")
    bmap("n", "gy", vim.lsp.buf.type_definition, "Goto type definition")
    bmap("n", "K", vim.lsp.buf.hover, "Hover documentation")
    bmap("n", "gK", vim.lsp.buf.signature_help, "Signature help")
    bmap("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
    bmap("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    bmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    bmap({ "n", "x" }, "<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/inlayHint", buf) then
      bmap("n", "<leader>uh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
      end, "Toggle inlay hints")
    end

    if client and client.name == "tinymist" then
      bmap("n", "<leader>cp", function()
        local pdf = vim.fn.expand("%:p:r") .. ".pdf"
        if vim.fn.filereadable(pdf) == 1 then
          vim.system({ "open", "-a", "sioyek", pdf }, { detach = true })
        else
          vim.notify("PDF not found yet — wait for tinymist export or save", vim.log.levels.WARN)
        end
      end, "Open PDF in Sioyek")
    end
  end,
})
