# Personal MacBook Pro (aarch64). Replaces Francos-MacBook-Air.
{
  features,
  home,
  mkPkgs,
  ...
}:
{
  imports = with features; [
    base
    personal
  ];

  nixpkgs.pkgs = mkPkgs {
    system = "aarch64-darwin";
    channel = "stable";
  };

  dotfiles.users.franco-grobler = {
    description = "Franco Grobler";
    modules = with home; [
      base
      dev
      terminal
      monitor
      personal
    ];
  };
}
