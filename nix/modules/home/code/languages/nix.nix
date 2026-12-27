# Nix. The server nvim runs is nixd, installed in core/nix-tools.nix, for its
# completion on nixos/darwin/home-manager options. nil is what LazyVim's nix
# extra would enable; nvim/lua/plugins/lang/nix.lua turns it off.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nil
    nixfmt
    statix
  ];
}
