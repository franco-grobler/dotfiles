# Version control.
{ features, ... }:
{
  imports = with features; [
    gh
    git
    git-cliff
    glab
    jujutsu
    lazygit
    worktrunk
  ];
}
