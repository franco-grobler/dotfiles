{ pkgs, ... }:
{
  home = {
    packages = [ pkgs.just ];
    shellAliases.justg = "just --global-justfile";
  };

  xdg.configFile."just/justfile".source = ./justfile;
}
