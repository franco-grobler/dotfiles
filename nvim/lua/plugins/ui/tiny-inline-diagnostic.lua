-- tiny-inline-diagnostic: replaces Neovim's built-in diagnostic virtual text,
-- which is a single line that gets cut off at the window edge. This version
-- wraps long messages onto extra lines so the whole message stays readable.
return {
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    opts = {
      preset = "modern",
      options = {
        show_source = { enabled = true, if_many = true },
        -- Wrap messages that would run past the window edge.
        overflow = { mode = "wrap", padding = 2 },
        -- Show every diagnostic on a line, not only the first one.
        multilines = { enabled = true, always_show = true },
        show_all_diags_on_cursorline = true,
      },
    },
  },
  -- Turn off the built-in virtual text so messages don't show up twice.
  {
    "neovim/nvim-lspconfig",
    opts = { diagnostics = { virtual_text = false } },
  },
}
