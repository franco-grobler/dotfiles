# Nix. The server nvim runs is nixd, installed in core/nix-tools.nix, for its
# completion on nixos/darwin/home-manager options.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nixfmt
    statix
  ];
}
