# Work-only macOS apps, merged into the homebrew baseline.
#
# No `masApps`: the App Store is disabled on the work mac, so App Store apps
# would fail activation. Use a cask instead where one exists.
#
# No google-chrome either: MDM installs it in /Applications, and a second
# cask copy fights it for the http(s) handler.
{
  homebrew = {
    brews = [
      "colima" # local docker VM; see home/container/colima/
      "mole"
    ];

    casks = [
      "adobe-acrobat-reader"
      "claude"
      "coderabbit" # CLI only; not packaged in nixpkgs
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-teams"
      "qmk-toolbox"
      "skim"
      "sonarqube-cli"
      "tailscale-app"
      "vial"
    ];
  };
}
