-- clangd extra: clangd LSP with the usual switch-source-header keymap,
-- treesitter c/cpp, and clang-format via conform.
--
-- Used rarely, so clangd and clang-format are not installed globally --
-- `mason = false` configures and enables the server but resolves it from
-- PATH. One nixpkgs package covers both:
--
--     packages = [ pkgs.clang-tools ];   # clangd + clang-format
--
-- codelldb is not installed, so there is no debugging; see core/lsp.lua.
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
}
