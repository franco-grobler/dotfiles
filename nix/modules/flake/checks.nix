# Makes `nix flake check` mean something.
#
# `darwinConfigurations` and `nixosConfigurations` are not outputs that
# `nix flake check` builds, so without this the command is very nearly a no-op
# and CI has to enumerate the hosts by hand. Re-exposing each host's toplevel
# as a check puts every machine behind the one command, locally and in CI.
#
# Hosts are filtered to the system currently being evaluated, so a linux runner
# checks the linux hosts and a mac checks the macs; `nix flake check --all-systems`
# still only *evaluates* the rest, which is the useful half on the wrong kernel.
{
  config,
  inputs,
  lib,
  ...
}:
{
  perSystem =
    { pkgs, system, ... }:
    let
      forSystem = lib.filterAttrs (
        _: host: host.pkgs.stdenv.hostPlatform.system == system
      );

      checksFor =
        prefix: toplevel: hosts:
        lib.mapAttrs' (
          name: host: lib.nameValuePair "${prefix}-${name}" (toplevel host)
        ) (forSystem hosts);
    in
    {
      checks =
        checksFor "darwin" (host: host.system) config.flake.darwinConfigurations
        // checksFor "nixos" (
          host: host.config.system.build.toplevel
        ) config.flake.nixosConfigurations
        // checksFor "home" (
          host: host.activationPackage
        ) config.flake.homeConfigurations
        # The laptop's disk layout, which no host imports. Builds the script the
        # disko command would run, the same way it does.
        // lib.optionalAttrs (system == "x86_64-linux") {
          disk-nixos-x8664 = import "${inputs.disko}/cli.nix" {
            inherit pkgs;
            mode = "destroy,format,mount";
            diskoFile = ../nixos/hosts/nixos-x8664/disk.nix;
            device = "/dev/disk/by-path/example";
          };
          # Hyprland starts on its stock config when it can't read ours, so an
          # update can lose the whole desktop without failing a build.
          hyprland-config =
            let
              host = config.flake.nixosConfigurations.nixos-x8664.config;
              user = lib.head (lib.attrValues host.home-manager.users);
            in
            pkgs.runCommand "hyprland-config" { } ''
              export HOME=$TMPDIR XDG_RUNTIME_DIR=$TMPDIR
              ${lib.getExe' host.programs.hyprland.package "Hyprland"} --verify-config \
                --config ${user.xdg.configFile."hypr/hyprland.lua".source} | tee $out
            '';
        };
    };
}
