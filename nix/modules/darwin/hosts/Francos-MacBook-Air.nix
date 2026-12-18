# Personal MacBook Air (aarch64). Being replaced by Francos-MacBook-Pro;
# delete this file, its nix.custom.conf hash comment and its rows in the docs
# once the Air is handed off.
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

  dotfiles.users.francogrobler = {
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
