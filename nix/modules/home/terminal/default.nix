# Terminal emulators and the multiplexer.
{ features, ... }:
{
  imports = with features; [
    ghostty
    tmux
    tmuxinator
    sesh
  ];
}
