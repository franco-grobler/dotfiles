# The system-wide /etc/zshrc. nix-darwin enables zsh by default, and its
# /etc/zshrc runs before home-manager's .zshrc -- so everything it does that
# home-manager does again is paid for twice on every shell.
{
  programs.zsh = {
    # compinit is ~0.9s here (compaudit walking every fpath dir in the store),
    # and home-manager's .zshrc runs it again with the full fpath. Keep only
    # that one. The fpath setup and bashcompinit in /etc/zshrc are unaffected.
    enableGlobalCompInit = false;

    # `promptinit; prompt suse` -- starship replaces the prompt straight after.
    promptInit = "";
  };
}
