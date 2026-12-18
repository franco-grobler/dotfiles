# Replacing a Mac

The flake rebuilds the new Mac's software and settings, and 1Password holds the
secrets. Everything else on the old Mac has to be copied across by hand, or it
is lost when the old Mac is wiped. Work through this before you hand it off.

## In the repo

- [ ] Merge everything you want on the new Mac into `main`. Bootstrapping clones
  `main` from the GitHub mirror.
- [ ] Add the new host file (see [Adding a
  host](prerequisites.md#adding-a-host)). Keep the old one so the old Mac
  can still switch until it goes.
- [ ] Capture any macOS settings you changed by hand into
  `nix/modules/darwin/system/macos-defaults.nix`. `just nix-diff` only
  compares keys the config already sets, so it will not show a setting the
  config does not cover. Go through System Settings for anything you changed
  recently.
- [ ] Look through `git stash list` and local-only branches (`git branch -vv`,
  marked `gone`), and push or delete them.
- [ ] Copy `.claude/settings.local.json` if you want its permissions. It is not
  committed.

## Not covered by the flake

- [ ] **1Password**: have the Secret Key or Emergency Kit to hand. Every other
  step depends on signing in.
- [ ] **Other repos**: push unpushed branches and stashes, and save any `.env`
  files that are not in 1Password.
- [ ] **Shell history**: atuin keeps it in `~/.local/share/atuin`. Copy that
  directory unless atuin sync is set up.
- [ ] **Container data**: colima and Apple `container` volumes and images. The
  config comes across, the data does not.
- [ ] **VPN**: check where the homelab VPN tunnel config lives. Forgejo and the
  nix cache are only reachable through it away from home.
- [ ] **Apps**: browser profiles if they are not synced, licences, and anything
  device-bound such as authenticator apps.
- [ ] **The App Store**: sign in on the new Mac before bootstrapping; `mas`
  needs it.

## Not needed

These are rebuilt from the repo or 1Password, so do not copy them:

- `~/.ssh/<host>/key.pub`: `just ssh-keys`
- `~/.config/nix/nix.conf`: `just nix-token`
- everything under `~/.config` that home-manager links

## Both Macs at once

The two Macs have different host files, so they can both switch while you move
over. Each switch sets the Mac's `LocalHostName` to its host file's name.

## Retiring the old Mac

Once the new Mac is set up and nothing is left on the old one:

- [ ] Delete the old host file from `nix/modules/darwin/hosts/`.
- [ ] Remove its rows from `docs/src/introduction.md`, `nix/README.md` and the
  account table in [Before you start](prerequisites.md), and its comment in
  `nix/modules/darwin/system/nix-daemon.nix` (keep the hash while another
  host still needs it).
- [ ] Sign out of iCloud and the App Store, and deauthorise Find My before the
  wipe.
