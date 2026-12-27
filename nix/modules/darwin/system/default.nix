# macOS system configuration that has nothing to do with which user you are.
{ features, ... }:
{
  imports = with features; [
    firewall
    host-name
    nix-daemon
    locale
    macos-defaults
    touch-id
    zsh
  ];
}
