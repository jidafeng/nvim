return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.keymap = {
        preset = "default",
      }
      opts.sources = opts.sources or {}
      opts.sources.default = { "lsp", "path" }
      opts.completion = opts.completion or {}
      opts.completion.ghost_text = { enabled = false }
      opts.completion.list = {
        selection = { preselect = true, auto_insert = false },
      }
    end,
  },
}
