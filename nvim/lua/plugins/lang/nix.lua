-- nix extra: treesitter nix, nixfmt via conform, statix via nvim-lint. Its
-- nil_ls is swapped for nixd, which evaluates this flake and so completes
-- nixpkgs packages and nix-darwin/nixos/home-manager options.
-- Your own toolchain (nixfmt, statix) is installed in
-- nix/modules/home/code/languages/nix.nix.
return {
  { import = "lazyvim.plugins.extras.lang.nix" },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local flake = ('(builtins.getFlake "git+file://%s?dir=nix")'):format(
        vim.fn.expand("~/dotfiles")
      )
      local host = vim.uv.os_gethostname():gsub("%..*$", "")
      local class = vim.fn.has("mac") == 1 and "darwin" or "nixos"
      local system = ('%s.%sConfigurations."%s"'):format(flake, class, host)
      local home = ('%s.homeConfigurations."%s@%s"'):format(
        flake,
        vim.env.USER,
        host
      )

      opts.servers = opts.servers or {}
      -- Both at once would duplicate completions and hovers.
      opts.servers.nil_ls = { enabled = false }
      opts.servers.nixd = {
        settings = {
          nixd = {
            nixpkgs = { expr = system .. ".pkgs" },
            options = {
              [class] = { expr = system .. ".options" },
              ["home-manager"] = { expr = home .. ".options" },
            },
          },
        },
      }
    end,
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        -- Matches `nix fmt`, in nix/modules/flake/formatter.nix.
        nixfmt = { prepend_args = { "--width=80" } },
      },
    },
  },
}
