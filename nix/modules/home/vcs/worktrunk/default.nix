# Worktrunk: a worktree per branch, each with the primary worktree's .env files
# and its own tmux session.
#
#   wt-clone URL            bare clone plus a worktree for the default branch
#   wt-clone -S URL         the same without tmux sessions
#   wt switch -c BRANCH     new branch, worktree and session
#   wt remove               drop all three, keeping an unmerged branch
#   wt step prune           the same for everything already merged
#
# Claude Code goes through `wt` by way of the worktrunk plugin (ai/claude), not
# claudeCodeIntegration, which needs home-manager to own settings.json.
{ pkgs, ... }:
let
  script =
    name: runtimeInputs:
    pkgs.writeShellApplication {
      inherit name runtimeInputs;
      text = builtins.readFile ./${name}.sh;
    };
in
{
  programs.worktrunk = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
  };

  home.packages = with pkgs; [
    (script "wt-clone" [
      coreutils
      git
      worktrunk
    ])
    (script "wt-link-env" [
      coreutils
      git
    ])
    (script "wt-session" [
      git
      tmux
    ])
  ];

  xdg.configFile."worktrunk/config.toml".source = ./config.toml;
}
