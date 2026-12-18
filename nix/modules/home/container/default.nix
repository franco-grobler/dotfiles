# Container runtime and the TUI for it.
{ features, ... }:
{
  imports = with features; [
    docker-cli
    docker-contexts
    lazydocker
  ];
}
