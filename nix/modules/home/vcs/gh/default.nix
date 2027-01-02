{ pkgs, ... }:
{
  home.packages = [ pkgs.gh ];

  # Only the preferences. gh keeps its logins in hosts.yml: `gh auth switch`
  # rewrites it, and the token goes in there when there is no keyring to hold it.
  xdg.configFile."gh/config.yml".source = ./config.yml;
}
