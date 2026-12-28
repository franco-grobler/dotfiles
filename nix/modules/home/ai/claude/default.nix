# Claude Code writes to its own settings.json -- `/plugin` stores marketplaces
# and enabled plugins there -- so a read-only store symlink makes those
# operations fail. `mkOutOfStoreSymlink` keeps the file declarative while
# leaving it writable: edits from either side land in the working copy, and
# `git diff` shows what the tool changed.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  home = {
    # macOS gets Claude Code from Homebrew (claude-code cask); install
    # the nix build everywhere else.
    packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.claude-code ];
    sessionVariables.CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
  };

  xdg.configFile = {
    "claude/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.dotfiles.root}/nix/modules/home/ai/claude/settings.json";
    # Instructions for every session, in any repo. Linked for the same reason:
    # Claude can edit its own memory files.
    "claude/CLAUDE.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.dotfiles.root}/nix/modules/home/ai/claude/CLAUDE.md";
  };
}
