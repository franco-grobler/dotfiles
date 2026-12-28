# Identity-independent git. `user.*` and the signing key live in the personal /
# work profiles, so the two macs sign as different people while sharing every
# alias and default below.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  # GitHub is reached over ssh, so this only covers the occasional https
  # remote. Either way it stays off disk: the `store` helper would write the
  # password in cleartext to ~/.git-credentials, which is the one secret in
  # this config that would not live in 1Password.
  credentialHelper = if isDarwin then "osxkeychain" else "cache --timeout=86400";

  # `op-ssh-sign` ships with the 1Password desktop app, not the CLI: the
  # `_1password-cli` package only installs `$out/bin/op`, so pointing the
  # signer there yields a store path with no binary behind it ("No such file
  # or directory" at commit time). On linux the GUI package symlinks
  # `$out/bin/op-ssh-sign`, and it is already in the closure via
  # home/desktop/gui-apps.nix on every host that imports this module.
  opSshSign =
    if isDarwin then
      "/Applications/1Password.app/Contents/MacOS/op-ssh-sign"
    else
      lib.getExe' pkgs._1password-gui "op-ssh-sign";
in
{
  # `git cleanup`. A script on PATH, as it is too long for an alias.
  home.packages = [
    (pkgs.writeShellApplication {
      name = "git-cleanup";
      runtimeInputs = [ pkgs.git ];
      text = builtins.readFile ./git-cleanup.sh;
    })
  ];

  programs = {
    git = {
      enable = true;
      settings = {
        alias = {
          add-and-commit = "!f() { git add \"$1\" && git commit -m \"$2\"; }; f";
          # Re-index everything so newly .gitignore'd files drop out of tracking.
          cleanup-untracked = "!git rm -r --cached -q . && git add .";
          # Structural (syntax-aware) diff via difftastic, for when delta's
          # line diff is noisy: reformatting, moved blocks, reindentation.
          dft = "-c diff.external=difft diff";
          dlog = "-c diff.external=difft log --ext-diff -p";
          dshow = "-c diff.external=difft show --ext-diff";
          prettylog = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(r) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
          # Force-push that refuses if the remote has commits you have not
          # integrated, even after a background fetch updated the lease.
          # Any alias that pushes also has to be denied by name in
          # ai/claude/settings.json and ai/opencode/opencode.jsonc.
          pushf = "push --force-with-lease --force-if-includes";
          root = "rev-parse --show-toplevel";
        };
        branch = {
          autosetuprebase = "always";
          # Most recently touched branches first.
          sort = "-committerdate";
        };
        color.ui = true;
        column.ui = "auto";
        # The full diff under the message while writing it.
        commit.verbose = true;
        core = {
          askPass = "";
          # Built-in file watcher, so `status` stops walking the whole tree.
          fsmonitor = true;
          untrackedCache = true;
        };
        credential.helper = credentialHelper;
        # Diffs. histogram gives tighter hunks than myers on reshuffled code;
        # moved lines are coloured as moves (ignoring reindentation) instead of
        # a delete plus an add; a/ b/ become i/ w/ c/ so you can tell what is
        # being compared at a glance.
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          colorMovedWS = "allow-indentation-change";
          mnemonicPrefix = true;
          renames = "copies";
          submodule = "log";
          tool = "difftastic";
        };
        difftool = {
          difftastic.cmd = ''difft "$LOCAL" "$REMOTE"'';
          prompt = false;
        };
        fetch = {
          all = true;
          prune = true;
          pruneTags = true;
          # Keeps the commit-graph current, which speeds up log --graph.
          writeCommitGraph = true;
        };
        # The personal account. The work profile logs in as a separate one, and
        # switches back to this for ~/Code/Personal and the dotfiles.
        github.user = "franco-grobler";
        # Lets `git log --show-signature` / `git verify-commit` check ssh
        # signatures locally; without it git reports "No signature" even on
        # signed commits. GitHub does not read it. The profiles fill the file
        # with the identities they sign as.
        gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
        grep = {
          lineNumber = true;
          patternType = "perl";
        };
        help.autocorrect = "prompt";
        init.defaultBranch = "main";
        log.date = "iso";
        merge = {
          autoStash = true;
          # Show the base as well as both sides in conflicts; zdiff3 trims the
          # lines common to all three so the markers only wrap what differs.
          conflictStyle = "zdiff3";
          tool = "nvimdiff";
        };
        mergetool = {
          keepBackup = false;
          prompt = false;
        };
        pager.difftool = true;
        pull.rebase = true;
        push = {
          # First push of a new branch sets its upstream, no `-u origin <branch>`.
          autoSetupRemote = true;
          default = "simple";
          followTags = true;
          useForceIfIncludes = true;
        };
        rebase = {
          autoSquash = true;
          autoStash = true;
          # Deleting a line in `rebase -i` aborts instead of dropping the
          # commit; use `drop` to mean it.
          missingCommitsCheck = "error";
          # Moves stacked branches along when rebasing the one below them.
          updateRefs = true;
        };
        # Remember conflict resolutions and replay them on the next rebase.
        rerere = {
          autoUpdate = true;
          enabled = true;
        };
        status.submoduleSummary = true;
        tag = {
          gpgSign = true;
          sort = "version:refname";
        };
        # https clones still push over ssh, through the 1Password agent.
        url."git@github.com:".pushInsteadOf = "https://github.com/";
      };

      ignores = [
        ".DS_Store"
        "*.swp"
        ".direnv/"
      ];

      signing = {
        format = "ssh";
        signByDefault = true;
        signer = opSshSign;
      };
    };

    # Pager for diff/log/show/blame and `add -p`. `n`/`N` jump between files.
    delta = {
      enable = true;
      enableGitIntegration = true;
      enableJujutsuIntegration = true;
      options = {
        dark = true;
        hyperlinks = true;
        line-numbers = true;
        # Tie in with diff.colorMoved above.
        map-styles = "bold purple => syntax magenta, bold cyan => syntax blue";
        navigate = true;
        side-by-side = false;
        # Installed by core/bat.nix; delta reads custom themes from bat's cache.
        syntax-theme = "tokyonight_moon";
      };
    };

    # Only installs `difft`: its git integration sets diff.external globally,
    # which would take `git diff` away from delta. It is reached through the
    # `git dft` aliases and `git difftool` instead.
    difftastic.enable = true;
  };
}
