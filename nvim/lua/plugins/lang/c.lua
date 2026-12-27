-- clangd extra: clangd LSP with the usual switch-source-header keymap,
-- treesitter c/cpp, and clang-format via conform.
--
-- Used rarely, so clangd and clang-format are not installed globally --
-- `mason = false` configures and enables the server but resolves it from
-- PATH. One nixpkgs package covers both:
--
--     packages = [ pkgs.clang-tools ];   # clangd + clang-format
--
-- The debugger, codelldb, is global: nix installs it for Rust as well.
return {
  { import = "lazyvim.plugins.extras.lang.clangd" },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = { mason = false },
      },
    },
  },

  -- codelldb listens on IPv4 only, and the extra connects to `localhost`,
  -- which macOS resolves to ::1 first.
  {
    "mfussenegger/nvim-dap",
    opts = function()
      require("dap").adapters.codelldb.host = "127.0.0.1"
    end,
  },
}
