# Personal-only macOS apps, merged into the homebrew baseline.
{ config, features, ... }:
{
  imports = with features; [
    proxy-discovery
    samba-mount
  ];

  dotfiles.sambaMount = {
    server = "router.trusted.lab.bamboo.grobler.fyi";
    share = "data";
    mountPoint = "${
      config.users.users.${config.system.primaryUser}.home
    }/Network/Bamboo-Share";
  };

  # Appended to the settings every mac gets (darwin/system/nix-daemon.nix). Not
  # on the work mac, which should not trust a key from the homelab.
  environment.etc."nix/nix.custom.conf".text = ''
    # The homelab's pull-through cache (homelab-infra, docs/runbooks/nix-cache.md).
    # It advertises priority 10, so it is tried before cache.nixos.org's 40.
    # The key is `nix_cache_public_key` in that repo's group_vars/all.yml.
    extra-substituters = http://cache.k8s.lab.bamboo.grobler.fyi
    extra-trusted-public-keys = cache.k8s.lab.bamboo.grobler.fyi-1:PvYD0it5/w9fPBsDp0lI1xzr8Twe1jfKcfD2ouR1swY=
  '';

  homebrew = {
    brews = [
      "cocoapods"
      "mas"
      "mole"
      {
        # A Docker API over Apple's `container`, for the docker CLI's
        # `container` context (home/profile/personal/). Run as a login service.
        name = "socktainer";
        start_service = true;
      }
    ];

    casks = [
      "claude"
      "creality-print"
      "drawio"
      "freecad"
      {
        # Ships without a checksum, so it can't meet the global require_sha.
        name = "google-gemini";
        args.require_sha = false;
      }
      {
        # Personal only: the work mac gets Chrome from MDM in /Applications.
        # Ships without a checksum, so it can't meet the global require_sha.
        # Lives in /Applications (not ~/Applications) because Playwright's
        # `chrome` channel only looks there.
        name = "google-chrome";
        args = {
          require_sha = false;
          appdir = "/Applications";
        };
      }
      "inkscape"
      "keka"
      "skim"
      "qmk-toolbox"
    ];

    masApps = {
      "1Password for Safari" = 1569813296;
      Numbers = 361304891;
      Vimlike = 1584519802;
      Wireguard = 1451685025;
    };
  };
}
