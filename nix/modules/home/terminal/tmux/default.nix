{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Resolve through Nix rather than hardcoding ~/.config and ~/.local/share,
  # so the config still works if XDG_CONFIG_HOME/XDG_DATA_HOME are moved.
  tmuxConfigDir = "${config.xdg.configHome}/tmux";
  tmuxDataDir = "${config.xdg.dataHome}/tmux";
  cfg = config.dotfiles.tmux;

  # What a bare `tmux` runs. An existing server is just attached to; a new one
  # always opens on the Dotfiles project, and on hosts with restoreOnStart the
  # last resurrect snapshot is laid back in around it. This replaces
  # continuum's own auto-restore, which would fire twice here (continuum.tmux
  # is sourced twice, see below) and race itself into duplicate windows.
  # Restoring alongside Dotfiles is safe: resurrect skips panes that exist.
  tmuxStart = pkgs.writeShellApplication {
    name = "tmux-start";
    runtimeInputs = [
      pkgs.tmux
      pkgs.tmuxinator
    ];
    text = ''
      if tmux has-session 2>/dev/null; then
        exec tmux attach
      fi

      tmuxinator start Dotfiles --no-attach --suppress-tmux-version-warning=true >/dev/null
      ${lib.optionalString cfg.restoreOnStart ''
        tmux run-shell ${pkgs.tmuxPlugins.resurrect}/share/tmux-plugins/resurrect/scripts/restore.sh
      ''}
      exec tmux attach -t Dotfiles
    '';
  };
in
{
  options.dotfiles.tmux.restoreOnStart = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Restore the last resurrect snapshot when a new tmux server is started
      with a bare `tmux`. Snapshots are saved everywhere either way.
    '';
  };

  config = {
    home = {
      packages = [ tmuxStart ];

      # A running server keeps the store paths from the generation it last read,
      # and a GC leaves them dangling: bindings fail with exit 127 and, worse,
      # default-command (set by sensible) points at a deleted
      # reattach-to-user-namespace, so every new pane dies on the spot. Re-source
      # the new config after each switch. sensible only sets default-command
      # while it is still the default, so unset it first or the stale value
      # survives the reload.
      activation.reloadTmux = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        (
          # A darwin-rebuild switch runs this with TERM=unknown, and tmux won't
          # even talk to a running server with a terminal it doesn't know.
          export TERM=dumb
          if tmuxError=$(${lib.getExe pkgs.tmux} has-session 2>&1); then
            run ${lib.getExe pkgs.tmux} set-option -gu default-command || true
            run ${lib.getExe pkgs.tmux} source-file ${lib.escapeShellArg "${tmuxConfigDir}/tmux.conf"} || true
          else
            # Normal when tmux isn't running. Printed anyway: a skipped reload
            # leaves a running server on the old config.
            echo "tmux config not reloaded: ''${tmuxError:-has-session failed}" >&2
          fi
        )
      '';
    };

    programs = {
      # Only a bare `tmux` outside tmux goes through tmux-start; anything with
      # arguments, or run from inside a session, is the real binary.
      zsh.initContent = ''
        tmux() {
          if (( $# == 0 )) && [[ -z $TMUX ]]; then
            tmux-start
          else
            command tmux "$@"
          fi
        }
      '';

      tmux = {
        enable = true;
        baseIndex = 1;
        escapeTime = 0;
        historyLimit = 1000000;
        keyMode = "vi";
        mouse = true;
        secureSocket = false;
        # The terminal tmux *emulates* for the programs inside it, not the one it
        # is running in. Passing the outer $TERM through makes those programs
        # believe they are talking to Ghostty directly and emit sequences tmux
        # does not implement, which renders as subtly wrong colours.
        terminal = "tmux-256color";
        plugins = with pkgs.tmuxPlugins; [
          sensible
          yank
          resurrect
          continuum
          tmux-fzf
          fzf-tmux-url
        ];

        # The static settings live in tmux.conf; only the lines that need a path
        # or a store path are built here.
        extraConfig = builtins.readFile ./tmux.conf + ''

          # nixpkgs pins resurrect to 2022-05-01, which predates its XDG support
          # and defaults to ~/.tmux/resurrect. The existing save history lives
          # under XDG_DATA_HOME, so point it there or every restore silently
          # finds nothing.
          set -g @resurrect-dir "${tmuxDataDir}/resurrect"

          source-file ${tmuxConfigDir}/theme.conf
          source-file ${tmuxConfigDir}/keybindings.conf

          # Reload the Home Manager-generated entrypoint, not this fragment.
          bind R source-file ${tmuxConfigDir}/tmux.conf \; display-message "tmux config reloaded"

          # Must stay last. Home Manager emits plugin run-shell lines *before*
          # extraConfig, so the status-right in theme.conf wipes the
          # #{continuum_save} hook that continuum appends there -- which silently
          # stops all automatic saving. Re-run continuum here so it re-arms
          # against the final status-right.
          run-shell ${pkgs.tmuxPlugins.continuum}/share/tmux-plugins/continuum/continuum.tmux
        '';
      };
    };

    xdg.configFile = {
      "tmux/theme.conf".source = ./theme.conf;
      "tmux/keybindings.conf".source = ./keybindings.conf;
    };
  };
}
