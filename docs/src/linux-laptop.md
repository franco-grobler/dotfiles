# Encrypting the Linux laptop

`nixos-x8664` was installed on one unencrypted partition. Encrypting it means
wiping the disk and installing again: the flake rebuilds the system, and your
own files come back from a backup.

Afterwards the laptop asks for a passphrase at every boot, before anything else
starts. Two things follow from that:

- It only protects the laptop while it is **off**. Asleep, the disk is still
  unlocked, so shut it down to travel.
- A reboot over ssh leaves it waiting at the passphrase prompt until someone
  types it on the laptop itself.

There is a quicker way: after the backup in step 1, use the [ready-made
installer](installer.md) and come back to step 6 for your files and connections.
This page is the way that needs nothing from the homelab.

You need a USB stick for the installer, a wired connection if you can (Wi-Fi
works too), a Mac for the backup, and this page open on something other than the
laptop.

## 1. Back up

Everything on the disk is erased, and the flake only brings back what is in it.

- [ ] Push every branch and stash you want to keep, in every repo.

- [ ] Check that you can sign in to 1Password without the laptop.

- [ ] Wi-Fi and WireGuard connections hold private keys that only root can read.
  Put a copy in your home folder, so that the backup includes it:

  ```bash
  sudo tar -C /etc/NetworkManager -czf ~/connections.tgz system-connections
  sudo chown "$USER" ~/connections.tgz
  ```

- [ ] Do the same for anything else outside your home folder that you want.
  Docker volumes are in `/var/lib/docker`.

- [ ] Copy your home folder to a Mac that has FileVault on. Run this on the Mac.
  It stays one file because a Mac's disk ignores case, so it can't hold
  every Linux file name:

  ```bash
  ssh nixos 'tar -C ~ --one-file-system --exclude=./.cache -czf - .' >~/laptop-home.tgz
  ```

- [ ] Open the backup before you trust it. List it, then read one file you care
  about:

  ```bash
  tar -tzf ~/laptop-home.tgz | wc -l
  tar -xzOf ~/laptop-home.tgz ./path/to/a/file | head
  ```

- [ ] Make a passphrase in 1Password and save it there. Use plain words: you
  type it at every boot, on a US keyboard layout. **There is no way in
  without it.**

## 2. Boot the installer

Download the minimal x86_64 ISO from
[nixos.org/download](https://nixos.org/download/#nixos-iso) and write it to the
USB stick, which erases the stick. On a Mac, find it with
`diskutil list external`, then:

```bash
diskutil unmountDisk /dev/diskN
sudo dd if=nixos-minimal.iso of=/dev/rdiskN bs=4m
```

Boot the laptop from it. If the boot menu lists the stick twice, pick the entry
**without** "UEFI". The layout is for a legacy BIOS boot, which is how the
laptop starts today.

Become root, and stay root until the end of step 5:

```bash
sudo -i
```

```bash
[ -d /sys/firmware/efi ] && echo "This is UEFI: restart and pick the other entry"
nmtui # only for Wi-Fi
export NIX_CONFIG="experimental-features = nix-command flakes"
nix shell nixpkgs#git nixpkgs#just
```

```bash
git clone https://github.com/franco-grobler/dotfiles.git
cd dotfiles
```

That is the GitHub mirror. Forgejo needs the homelab network and an ssh key.

## 3. Pick the disk

The installer may call the USB stick `/dev/sda`, so don't go by that name. Find
the internal disk by its size and model:

```bash
lsblk -d -o NAME,SIZE,MODEL,TRAN
ls -l /dev/disk/by-path/
```

Then set `DISK` to the `by-path` name that points at it. That name follows the
port the disk is plugged into, so it stays the same without the stick. Use the
one for the whole disk, not one ending in `-part1`:

```bash
DISK=/dev/disk/by-path/pci-0000:00:1f.2-ata-1 # yours will differ
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "$DISK"
```

**Everything on the disk this prints is about to be erased.** If it isn't the
laptop's own disk, stop.

## 4. Erase and encrypt it

Encryption only covers what is written from now on, so clear the old files
first. This prints `0` for an SSD and `1` for a hard disk:

```bash
cat "/sys/block/$(basename "$(readlink -f "$DISK")")/queue/rotational"
```

Run the line that matches:

```bash
blkdiscard -f "$DISK" # SSD: seconds
shred -v -n 1 "$DISK" # hard disk: hours
```

Then partition, encrypt and mount it at `/mnt`. It names the disk and waits for
you to type `yes`, then asks for the new passphrase twice:

```bash
host=nix/modules/nixos/hosts/nixos-x8664
nix run --inputs-from ./nix disko -- \
  --mode destroy,format,mount --argstr device "$DISK" "$host/disk.nix"
```

Check that `/mnt` is on `/dev/mapper/cryptroot`, and that `/mnt/boot` is there:

```bash
findmnt -R /mnt
```

## 5. Install

Record the new disk in the flake. GRUB gets the `by-path` name too, since
`/dev/sda` might be the USB stick right now:

```bash
just nix-hardware nixos-x8664 /mnt
sed -i "s|device = \"/dev/sda\"|device = \"$DISK\"|" "$host/default.nix"
git diff
```

The diff should add a `boot.initrd.luks.devices."cryptroot"` line and a `/boot`
file system, and put your disk's name in `default.nix`.

Install, then set your login password. Without one you can't log in:

```bash
nixos-install --flake ./nix#nixos-x8664 --no-root-passwd
nixos-enter --root /mnt -c 'passwd francogrobler'
```

Keep this checkout: it has the two changes that let the laptop boot.

```bash
cp -a . /mnt/home/francogrobler/dotfiles
nixos-enter --root /mnt -c 'chown -R francogrobler:users /home/francogrobler/dotfiles'
reboot
```

Take the USB stick out. The laptop should ask for the passphrase, then show the
login screen.

## 6. Finish

- [ ] Check that it is encrypted. `/` should be under a line of type `crypt`:

  ```bash
  lsblk -o NAME,TYPE,FSTYPE,MOUNTPOINTS
  ```

- [ ] Sign in to 1Password and turn on its ssh agent, then follow [After the
  first switch](new-mac/after-switch.md) for the ssh keys, the Forgejo
  remote and the git hooks.

- [ ] Commit the two changes on a branch and merge it. **Don't switch to `main`
  before then:** it still describes the old disk, and the laptop wouldn't
  boot. Run `just format` first, and correct the comment above
  `boot.loader.grub`.

- [ ] Copy your files back from the Mac, folder by folder. Unpacking the whole
  archive would put old files on top of the ones home-manager made:

  ```bash
  ssh nixos 'cat > ~/laptop-home.tgz' <~/laptop-home.tgz   # on the Mac
  tar -C ~ -xzf ~/laptop-home.tgz ./Code ./connections.tgz # on the laptop
  ```

- [ ] Restore the network connections:

  ```bash
  sudo tar -C /etc/NetworkManager -xzf ~/connections.tgz
  sudo chown -R root:root /etc/NetworkManager/system-connections
  sudo nmcli connection reload
  rm ~/connections.tgz
  ```

- [ ] The laptop has a new ssh host key, so ssh from other machines will refuse
  to connect until you clear the old one there:

  ```bash
  ssh-keygen -R nixos-x8664.lab.bamboo.grobler.fyi
  ```

  Do the same for any other name or address the error mentions.

- [ ] Once you have everything, delete `laptop-home.tgz` from the Mac and the
  laptop.

## If it doesn't boot

Your files are still there. Boot the installer again, repeat step 2 and the
`DISK=` line from step 3, then open the disk **without erasing it**. The mode is
only `mount` this time:

```bash
nix run --inputs-from ./nix disko -- \
  --mode mount --argstr device "$DISK" nix/modules/nixos/hosts/nixos-x8664/disk.nix
```

Then fix the configuration in the checkout on the laptop's disk, which has your
changes:

```bash
cd /mnt/home/francogrobler/dotfiles
```

Run the `nixos-install` line from step 5 again.
