# The homebrew baseline every mac gets. Role-specific apps are added by the
# personal / work profiles, which merge into these same lists.
#
# No `masApps` here: the work mac has the App Store disabled, so anything from
# it (and `mas` itself) lives in profile/personal/.
{
  homebrew = {
    enable = true;

    brews = [
      "opencode"
      "container"
      "llvm"
      # Instead of nixpkgs' -- see home/code/languages/docker.nix.
      "hadolint"
    ];

    casks = [
      {
        # In /Applications (not ~/Applications): git's commit signer is
        # hardcoded to /Applications/1Password.app (home/vcs/git.nix).
        name = "1password";
        args.appdir = "/Applications";
      }
      "claude-code"
      "figma"
      "ghostty"
      "slack"
    ];

    caskArgs = {
      appdir = "~/Applications";
      language = "en-ZA,en-GB";
      require_sha = true;
    };

    global = {
      autoUpdate = false;
      brewfile = true;
    };

    onActivation = {
      autoUpdate = false;
      upgrade = true;
      # Remove anything installed but not declared here or in a profile.
      cleanup = "uninstall";
    };
  };
}
