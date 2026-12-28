return {
  {
    "kawre/leetcode.nvim",
    -- `nvim leetcode` starts it from VimEnter, so it has to be loaded by then.
    lazy = vim.fn.argv(0, -1) ~= "leetcode",
    cmd = "Leet",
    build = ":TSUpdate html", -- if you have `nvim-treesitter` installed
    dependencies = {
      "nvim-telescope/telescope.nvim",
      "ibhagwan/fzf-lua",
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
    },
    opts = {
      arg = "leetcode",
      lang = "golang",
      theme = {
        ["alt"] = {
          bg = "#000000",
        },
        ["normal"] = {
          fg = "#AAAAAA",
        },
      },
      image_support = true,
    },
  },
}
