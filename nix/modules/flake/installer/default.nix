# An installer ISO with the `nixos-generic` host already built inside it, so
# installing copies files and needs neither a network nor a compiler. CI builds
# it (.forgejo/workflows/installer.yaml); docs/src/installer.md says how to use
# it.
{
  config,
  inputs,
  lib,
  ...
}:
let
  target = config.flake.nixosConfigurations.nixos-generic.config;
in
{
  perSystem =
    { pkgs, system, ... }:
    let
      install = pkgs.writeShellApplication {
        name = "install-nixos";
        # The rest comes from the installer itself: nixos-install, nixos-enter,
        # nix and sudo.
        runtimeInputs = with pkgs; [
          coreutils
          cryptsetup
          curl
          git
          gnugrep
          util-linux
        ];
        runtimeEnv = {
          SYSTEM = target.system.build.toplevel;
          PARTITION = lib.getExe' target.system.build.destroyFormatMount "disko-destroy-format-mount";
          # Not target's GRUB, which only does UEFI.
          GRUB_INSTALL = lib.getExe' pkgs.grub2 "grub-install";
          LOGIN = lib.head (lib.attrNames target.dotfiles.users);
        };
        text = builtins.readFile ./install.sh;
      };

      iso = inputs.nixpkgs.lib.nixosSystem {
        modules = [
          "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          {
            nixpkgs.hostPlatform = system;
            networking.hostName = "installer";
            environment.systemPackages = [ install ];
            services.getty.helpLine = lib.mkAfter ''

              To install Franco's setup on this machine, run `install-nixos`.
            '';

            image.baseName = lib.mkForce "nixos-generic-installer";
            isoImage = {
              storeContents = [ target.system.build.toplevel ];
              # The default level takes builder hours over a whole desktop, for
              # an ISO that is only slightly smaller.
              squashfsCompression = "zstd -Xcompression-level 6";
            };
          }
        ];
      };
    in
    lib.optionalAttrs (system == "x86_64-linux") {
      packages.installer-iso = iso.config.system.build.isoImage;
      # The ISO takes too long for every pull request. This is the part of it
      # that is ours, and building it runs shellcheck.
      checks.install-script = install;
    };
}
