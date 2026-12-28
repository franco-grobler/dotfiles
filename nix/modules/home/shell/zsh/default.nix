{ config, lib, ... }:
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    defaultKeymap = "viins";
    dotDir = "${config.xdg.configHome}/zsh";
    syntaxHighlighting.enable = true;

    # A full compinit is ~0.9s, nearly all of it compaudit checking every fpath
    # dir in the store for insecure permissions -- store paths are read-only,
    # so there is nothing to find. `-C` loads the dump without that check or a
    # rescan of fpath. The dump is rebuilt once a day so completions added by a
    # rebuild still show up, and immediately with `rm $ZDOTDIR/.zcompdump`.
    completionInit = ''
      autoload -U compinit
      _zcompdump=''${ZDOTDIR:-$HOME}/.zcompdump
      _zcompdump_stale=($_zcompdump(N.mh+24))
      if [[ ! -e $_zcompdump ]] || (( $#_zcompdump_stale )); then
        compinit && touch $_zcompdump
      else
        compinit -C
      fi
      unset _zcompdump _zcompdump_stale
    '';

    initContent = lib.mkMerge [
      # `just -g profile_zsh`: the first and last thing in .zshrc.
      (lib.mkOrder 100 ''
        if [[ -n $ZSH_PROFILE_STARTUP ]]; then zmodload zsh/zprof; fi
      '')
      (lib.mkOrder 3000 ''
        if [[ -n $ZSH_PROFILE_STARTUP ]]; then zprof; fi
      '')
      ''
        # hm-session-vars.sh guards itself with __HM_SESS_VARS_SOURCED, which is
        # exported and therefore inherited by every child process. Long-lived
        # parents (the tmux server, Ghostty) keep that flag set across a rebuild,
        # so shells they spawn skip the guard and keep the *old* values of
        # STARSHIP_CONFIG, EDITOR, etc. Re-source it unconditionally.
        unset __HM_SESS_VARS_SOURCED
        . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"

        # Dotfiles
        source "${config.xdg.configHome}/zsh/zshrc"
      ''
    ];
  };

  xdg.configFile."zsh/zshrc".source = ./zshrc;
}
