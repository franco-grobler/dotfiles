# `nh os switch` / `nh home switch` without having to remember which output
# class this host lives under.
{
  config,
  pkgs,
  hostName,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  outputClass =
    if isDarwin then
      "darwinConfigurations"
    else if isLinux then
      "nixosConfigurations"
    else
      "homeConfigurations";
in
{
  programs.nh = {
    enable = true;
    # On darwin every generation is a root-owned system one, out of a user
    # agent's reach, so the nix-gc daemon in
    # darwin/system/nix-daemon.nix collects them instead.
    clean = {
      enable = !isDarwin;
      extraArgs = "--keep-since 7d --keep 2";
    };
    flake = "${config.dotfiles.root}/nix#${outputClass}.${hostName}";
  };
}
