# Colima, a local docker VM for macOS. Only the work mac runs it (imported from
# profile/work/); the personal one builds through a remote context or Apple's
# `container` instead. Linux runs dockerd natively -- see nixos/docker.nix --
# so this whole module is a no-op there, including the profile, which is
# aarch64 + vz + virtiofs throughout.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  # The colima binary itself comes from homebrew (darwin/profile/work/), and
  # the docker client from docker-cli.nix.

  # Colima rewrites this file on every `start` -- it persists the merged config
  # back to disk -- so a read-only store symlink makes the VM fail to come up.
  # `mkOutOfStoreSymlink` keeps it declarative but writable: colima's edits land
  # in the working copy, and `git diff` shows what it changed.
  xdg.configFile."colima/default/colima.yaml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.dotfiles.root}/nix/modules/home/container/colima/colima.yaml";
}
