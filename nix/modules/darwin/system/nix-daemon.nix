# Determinate Nix owns /etc/nix/nix.conf — the file says so itself — so
# nix-darwin must not manage the daemon.
#
# The catch is that `nix.enable = false` also makes `nix.settings` and
# `nix.extraOptions` silently inert: nix-darwin then writes no nix.conf at all,
# so anything set there is config that looks authoritative and does nothing.
# Determinate's nix.conf ends with `!include nix.custom.conf`, which is the
# supported place for local settings, and nix-darwin can own that file.
{
  config,
  lib,
  ...
}:
let
  trustedUsers = lib.concatStringsSep " " (
    [ "root" ] ++ lib.attrNames config.dotfiles.users
  );
in
{
  nix.enable = false;

  environment.etc."nix/nix.custom.conf" = {
    # The Determinate installer wrote this file at install time, and nix-darwin
    # refuses to replace an /etc file whose contents it does not recognise.
    #
    # If activation aborts on another mac with "Unexpected files in /etc", add
    # that machine's `shasum -a 256 /etc/nix/nix.custom.conf` to this list. The
    # displaced file is kept as nix.custom.conf.before-nix-darwin.
    knownSha256Hashes = [
      # Francos-MacBook-Air (`francogrobler`).
      "afae59aee64e05709962ccbeef2efd48c6cbc80f4e65fce03f0a05c303914959"
      # Francos-MacBook-Pro -- the same template as below, with
      # `franco-grobler`.
      "187bce657e9172c5fa1fb434e7c823520c718d8b3a738539f20fcb4abc3fb8be"
      # CSLGPKPMH9Y4X -- the installer's file is the same three lines on every
      # mac with only the username changed, so this is that template with
      # `franco.grobler`. If activation still aborts, the installer wrote
      # something else there; add the real hash instead.
      "edd93e8508f86c16ae80e63d79edb3f440041f586d80c963e7cfa04bd3001fbc"
    ];

    text = ''
      trusted-users = ${trustedUsers}

      # nix-community serves the unstable cherry-picks (channels.nix) and the
      # community tooling; without it each mac rebuilds them from source.
      extra-substituters = https://devenv.cachix.org https://nix-community.cachix.org
      extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=

      # The homelab's pull-through cache (homelab-infra, docs/runbooks/nix-cache.md).
      # It advertises priority 10, so it is tried before cache.nixos.org's 40.
      # The key is `nix_cache_public_key` in that repo's group_vars/all.yml.
      extra-substituters = http://cache.k8s.lab.bamboo.grobler.fyi
      extra-trusted-public-keys = cache.k8s.lab.bamboo.grobler.fyi-1:PvYD0it5/w9fPBsDp0lI1xzr8Twe1jfKcfD2ouR1swY=
      # Away from home, a cache that does not answer is skipped after this long.
      connect-timeout = 3

      keep-outputs = true
      keep-derivations = true
    '';
  };

  launchd.daemons = {
    # Hard-link identical files across the store; typically a quarter or more of
    # it. Scheduled rather than `auto-optimise-store`, which races concurrent
    # builds on macOS (NixOS/nix#7273). nix-darwin's `nix.optimise` is inert
    # under `nix.enable = false`, hence the hand-rolled daemon pointing at
    # Determinate's nix.
    nix-optimise = {
      command = "/nix/var/nix/profiles/default/bin/nix store optimise";
      serviceConfig = {
        StartCalendarInterval = [
          {
            Weekday = 1;
            Hour = 3;
            Minute = 0;
          }
        ];
        ProcessType = "Background";
        LowPriorityIO = true;
      };
    };

    # Weekly GC, an hour before the optimise run so it has less to hard-link.
    # nh.nix leaves cleanup off on darwin and `nix.gc` is inert under
    # `nix.enable = false`, so without this nothing ever collects. Old system
    # generations go after 14 days; project roots (.devenv, .direnv, .devbox)
    # are never touched -- delete those directories to release them.
    nix-gc = {
      command = "/nix/var/nix/profiles/default/bin/nix-collect-garbage --delete-older-than 14d";
      serviceConfig = {
        StartCalendarInterval = [
          {
            Weekday = 1;
            Hour = 2;
            Minute = 0;
          }
        ];
        ProcessType = "Background";
        LowPriorityIO = true;
      };
    };
  };

  system.stateVersion = 6;
}
