-- go extra: gopls + goimports/gofumpt via conform, golangci-lint,
-- treesitter go/gomod/gosum/gowork, neotest-go, and nvim-dap + delve.
-- (delve itself comes from nix: modules/home/code/languages/go.nix.)
--
-- none-ls is deliberately left out. The go extra's none-ls block (the
-- gomodifytags and impl code actions) is `optional = true`, so it stays
-- inactive unless something else adds none-ls to the spec.
return {
  { import = "lazyvim.plugins.extras.lang.go" },
}
