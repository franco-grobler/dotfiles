# Installing on any PC

CI builds a USB installer with the whole setup already inside it: the same
shell, dev tools and desktop as the laptop. It works on most x86_64 PCs, starts
on UEFI and legacy BIOS, encrypts the disk, and needs no network.

The system it installs is the `nixos-generic` host. It carries drivers for
common hardware instead of a description of one machine.

You need a USB stick of 16 GB or more, and a disk of at least 40 GB in the PC.

For the laptop, back up first: do step 1 of [Encrypting the
laptop](linux-laptop.md#1-back-up).

## 1. Get the ISO

In Forgejo, open **Actions → Installer ISO** and run it, or use the last monthly
run. The end of the log has the `scp` command that copies the ISO from
`builder`. You need to be on the homelab network.

If `scp` says the file is gone, `builder` has cleaned up. Run the workflow
again.

Then write it to a USB stick, which erases the stick. On a Mac, find it with
`diskutil list external`, then:

```bash
diskutil unmountDisk /dev/diskN
sudo dd if=nixos-generic-installer.iso of=/dev/rdiskN bs=4m
```

## 2. Install

Turn off Secure Boot in the firmware settings, and boot from the stick. For
Wi-Fi, run `nmtui` first. The network is only used to clone this repo.

```bash
install-nixos
```

It asks for everything before it touches the disk:

1. Which disk to use. The stick itself is not listed.
2. The disk's name again, to confirm. **Everything on that disk is erased.**
3. A passphrase for the disk. Save it in 1Password first. **There is no way in
   without it.**
4. Your login password.
5. On a hard disk, whether to overwrite the old files first, which takes hours.
   An SSD is cleared in seconds without asking.

Then it copies the system over. When it says so, run `reboot` and take the stick
out.

## 3. Finish

- [ ] If there was no network, connect and clone the repo. Neovim's config and a
  few others are links into it:

  ```bash
  git clone https://github.com/franco-grobler/dotfiles.git ~/dotfiles
  ```

- [ ] Sign in to 1Password and turn on its ssh agent, then follow [After the
  first switch](new-mac/after-switch.md) for the ssh keys, the Forgejo
  remote and the git hooks. The ISO holds no secrets.

`just nix-switch` keeps the machine up to date as `nixos-generic`.

## Giving the machine a host of its own

Do this for a machine you keep: it gets its own name and only its own drivers.

1. Copy `nix/modules/nixos/hosts/nixos-x8664/default.nix` to a new folder in
   `hosts/`, and change `networking.hostName`. The laptop has its folder
   already.

2. Record the hardware, which also records the encrypted disk:

   ```bash
   just nix-hardware <host>
   ```

3. Replace the `boot.loader.grub` block and its comment. On UEFI, copy the block
   from `nixos-generic`. On legacy BIOS, `device` is the whole disk's name in
   `/dev/disk/by-path/`:

   ```nix
   boot.loader.grub = {
     enable = true;
     device = "/dev/disk/by-path/pci-0000:00:1f.2-ata-1";
     configurationLimit = 20;
   };
   ```

4. `git add` the folder and switch to it by name, since the hostname is still
   the old one:

   ```bash
   sudo nixos-rebuild switch --flake ./nix#<host>
   ```

5. Commit it. If the new system doesn't start, pick the previous one in GRUB's
   menu.
