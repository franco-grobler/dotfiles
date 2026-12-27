# The docker client on macOS, without a local daemon: builds go to a remote
# context (docker-contexts.nix), Apple's `container` (darwin/homebrew.nix), or
# colima on the macs that still run it (colima/). Linux runs dockerd natively
# instead -- see nixos/docker.nix -- so this is a no-op there.
{ lib, pkgs, ... }:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  home.packages = with pkgs; [
    docker
    docker-buildx
    docker-credential-helpers
  ];
}
