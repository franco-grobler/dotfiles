# One encrypted disk that starts on UEFI and legacy BIOS alike. The system finds
# its partitions by label, so the disk's own name is never recorded.
{
  disko.devices.disk.main = {
    type = "disk";
    # Not a real disk: install.sh points this link at the one you pick, just
    # before it is erased.
    device = "/dev/install-target";
    content = {
      type = "gpt";
      partitions = {
        # GRUB's boot code on a legacy BIOS.
        bios = {
          size = "1M";
          type = "EF02";
        };
        # Unencrypted: the kernel and initrd, which ask for the passphrase. FAT,
        # because UEFI firmware reads it too.
        boot = {
          size = "2G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "luks";
            name = "cryptroot";
            # Written by install.sh, in memory, and gone before it finishes.
            passwordFile = "/run/install-passphrase";
            # Lets TRIM reach an SSD.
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
