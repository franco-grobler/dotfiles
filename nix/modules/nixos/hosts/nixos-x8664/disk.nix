# How the disk is laid out when this machine is reinstalled. Not imported by the
# host: disko reads it from the installer, and `just nix-hardware` records the
# result. The steps are in docs/src/linux-laptop.md.
#
# `device` has no default on purpose. This erases the disk it is given, and in
# the installer /dev/sda can be the USB stick.
{ device, ... }:
{
  disko.devices.disk.main = {
    type = "disk";
    inherit device;
    content = {
      type = "gpt";
      partitions = {
        # The firmware is legacy BIOS. On GPT there is no MBR gap for GRUB's
        # boot code, so it needs this partition instead.
        bios = {
          size = "1M";
          type = "EF02";
        };
        # Unencrypted: GRUB loads the kernel and initrd from here, and the initrd
        # asks for the passphrase. Kernels are copied in, so leave some room.
        boot = {
          size = "2G";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/boot";
          };
        };
        root = {
          size = "100%";
          content = {
            type = "luks";
            name = "cryptroot";
            askPassword = true;
            # Lets TRIM reach an SSD. disko saves this in the LUKS header, so it
            # lasts even though nixos-generate-config doesn't record it.
            settings.allowDiscards = true;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
