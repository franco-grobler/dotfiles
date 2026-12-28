-- No LazyVim extra for Dart; flutter-tools drives the dartls setup itself.

-- .arb is Flutter's localization format -- JSON with a defined schema, but
-- an extension nothing recognises on its own.
vim.filetype.add({ extension = { arb = "json" } })

-- A pubspec is plain yaml, so `ft` can't pick it out.
local pubspec = { "BufReadPre pubspec.yaml", "BufNewFile pubspec.yaml" }

return {
  {
    "nvim-flutter/flutter-tools.nvim",
    ft = { "dart" },
    event = pubspec,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim", -- optional for vim.ui.select
    },
    config = true,
  },
  -- Cargo-style dependency management for pubspec.yaml.
  {
    "akinsho/pubspec-assist.nvim",
    event = pubspec,
    dependencies = { "plenary.nvim" },
    config = function()
      require("pubspec-assist").setup({})
    end,
  },
}
