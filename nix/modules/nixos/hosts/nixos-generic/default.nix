# Any x86_64 PC, with the same setup as the laptop and nothing about the
# hardware written down. The installer ISO carries this system prebuilt
# (modules/flake/installer), so nothing here may depend on the machine it lands
# on. A machine that is staying gets a host of its own.
{
  features,
  home,
  inputs,
  lib,
  mkPkgs,
  ...
}:
{
  imports = with features; [
    base
    docker
    desktop
    inputs.disko.nixosModules.disko
    ./disk.nix
  ];

  nixpkgs.pkgs = mkPkgs {
    system = "x86_64-linux";
    channel = "stable";
  };

  networking.hostName = "nixos-generic";

  hardware = {
    # Every disk controller in the initrd, and firmware for Wi-Fi and GPUs.
    enableAllHardware = true;
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    cpu.amd.updateMicrocode = true;
  };

  # Starts on both UEFI and legacy BIOS. NixOS looks after the UEFI half, at the
  # path firmware tries by default, so no boot entry has to be registered. The
  # BIOS half needs to know the disk, which a prebuilt system can't: "nodev"
  # leaves it out, and install.sh writes it once. Both read the same grub.cfg.
  boot.loader.grub = {
    enable = true;
    # Over disko, which would put its placeholder device here.
    devices = lib.mkForce [ "nodev" ];
    efiSupport = true;
    efiInstallAsRemovable = true;
    # Kernels get copied to /boot, a small partition of its own.
    configurationLimit = 20;
  };

  dotfiles.users.francogrobler = {
    description = "Franco Grobler";

    authorizedKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIJ9idmuyl8gR255rm13mXTRG/tt2aINtYuSEQG40TKF"
    ];
    modules = with home; [
      base
      dev
      terminal
      monitor
      desktop
      personal
    ];
  };
}
