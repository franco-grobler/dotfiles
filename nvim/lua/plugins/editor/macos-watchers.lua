-- macOS only: stop snacks' explorer and gitsigns from putting native file
-- watchers on the repo. On macOS libuv backs directory watchers with FSEvents,
-- and closing one blocks the whole editor until fseventsd answers. When
-- fseventsd is busy (Time Machine, Spotlight) that took 0.5-12s, so closing
-- the explorer and closing the last buffer (gitsigns detaching) froze nvim.
-- With these off both are ~20ms. Cost: the explorer and git signs no longer
-- notice changes made outside nvim (a commit from the shell, say) on their
-- own -- they catch up on the next refresh, save or reopen.
if vim.fn.has("mac") == 0 then
  return {}
end

return {
  {
    "folke/snacks.nvim",
    opts = { picker = { sources = { explorer = { watch = false } } } },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = { watch_gitdir = { enable = false } },
  },
}
