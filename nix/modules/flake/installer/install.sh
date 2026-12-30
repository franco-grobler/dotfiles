#!/usr/bin/env bash
# Erases a disk, encrypts it and installs the system this ISO carries. Runs as
# `install-nixos` on the ISO; default.nix sets the variables below.
set -euo pipefail

: "${SYSTEM:?}" "${PARTITION:?}" "${GRUB_INSTALL:?}" "${LOGIN:?}"
repo="https://github.com/franco-grobler/dotfiles.git"

die() {
  echo "$*" >&2
  exit 1
}

# Asks twice and sets REPLY.
ask_secret() {
  local again
  while true; do
    read -rsp "$1: "
    echo
    read -rsp "Again: " again
    echo
    [[ -z ${REPLY} || ${REPLY} != "${again}" ]] || return 0
    echo "Those were empty or not the same."
  done
}

[[ ${EUID} -eq 0 ]] || exec sudo "$0" "$@"
[[ -e /iso ]] || die "run this from the installer ISO"

# --- which disk ---------------------------------------------------------------

# The stick this is running from is not a choice.
stick="$(realpath "$(findmnt --noheadings --output SOURCE /iso)")"
parent="$(lsblk --noheadings --nodeps --paths --output PKNAME "${stick}")"
stick="${parent:-${stick}}"

disks=()
while read -r name type; do
  [[ ${type} == disk && ${name} != "${stick}" ]] || continue
  [[ ${name} != /dev/zram* && ${name} != /dev/fd* ]] || continue
  disks+=("${name}")
done < <(lsblk --noheadings --nodeps --paths --raw --output NAME,TYPE)
[[ ${#disks[@]} -gt 0 ]] || die "found no disk to install on"

echo "Disks in this machine:"
echo
lsblk --nodeps --paths --output NAME,SIZE,MODEL,TRAN "${disks[@]}"
echo
PS3="Install on which one? "
select disk in "${disks[@]}"; do
  [[ -z ${disk} ]] || break
done
[[ -n ${disk:-} ]] || die "no disk chosen, nothing was changed"

need=$(($(nix --extra-experimental-features nix-command path-info \
  --closure-size "${SYSTEM}" | grep -oE '[0-9]+$') + 12 * 1024 ** 3))
[[ $(blockdev --getsize64 "${disk}") -ge ${need} ]] ||
  die "${disk} is too small: this needs $((need / 1024 ** 3)) GiB"

echo
lsblk --paths --output NAME,SIZE,FSTYPE,LABEL,MODEL "${disk}"
echo
echo "EVERYTHING on ${disk} will be erased, for good."
read -rp "Type ${disk##*/} to go ahead: " answer
[[ ${answer} == "${disk##*/}" ]] || die "stopped, nothing was changed"

# Everything is asked before the disk is touched; the rest runs unattended.
echo
echo "The disk's passphrase: you type it at every start, on a US keyboard layout,"
echo "and there is no way in without it."
ask_secret "Disk passphrase"
passphrase="${REPLY}"
echo
ask_secret "Login password for ${LOGIN}"
password="${REPLY}"
unset REPLY

# Encryption only covers what is written from now on, so clear what was there.
overwrite=n
rotational="$(<"/sys/block/${disk##*/}/queue/rotational")"
if [[ ${rotational} == 1 ]]; then
  echo
  echo "This is a hard disk. Old files can be recovered from it until something"
  echo "writes over them, and overwriting all of it takes hours."
  read -rp "Overwrite it first? [y/N] " overwrite
fi

# --- erase, encrypt, mount ----------------------------------------------------

echo
echo "Erasing and encrypting ${disk}."

# Let go of the disk if an earlier try stopped halfway.
umount --recursive /mnt 2>/dev/null || true
cryptsetup close cryptroot 2>/dev/null || true

if [[ ${overwrite} == [yY]* ]]; then
  shred --verbose --iterations=1 "${disk}"
elif [[ ${rotational} == 0 ]]; then
  blkdiscard --force "${disk}" ||
    echo "This SSD can't be cleared at once; old files may be recoverable."
fi

ln -sfn "${disk}" /dev/install-target
# In memory, for disk.nix to read.
trap 'rm -f /run/install-passphrase' EXIT
(umask 077 && printf '%s' "${passphrase}" >/run/install-passphrase)
unset passphrase
# It traces every command, so only show that when something went wrong.
"${PARTITION}" --yes-wipe-all-disks &>/run/install-disk.log || {
  cat /run/install-disk.log >&2
  die "could not set up ${disk}"
}
rm -f /run/install-passphrase
[[ $(findmnt --noheadings --output SOURCE /mnt) == /dev/mapper/cryptroot ]] ||
  die "/mnt is not the encrypted disk"

# --- install ------------------------------------------------------------------

# No substituters: everything is on the ISO, and offline each one would have to
# time out first.
echo "Copying the system, which takes a while."
nixos-install --system "${SYSTEM}" --no-root-passwd --no-channel-copy \
  --option substituters ""

# The half of the boot loader that NixOS can't do without knowing the disk. See
# boot.loader.grub in the host.
"${GRUB_INSTALL}" --target=i386-pc --boot-directory=/mnt/boot "${disk}"

nixos-enter --root /mnt -c chpasswd <<<"${LOGIN}:${password}"
unset password

# Neovim's config and a few others are links into this checkout.
if curl --silent --head --max-time 10 --output /dev/null "${repo}" &&
  git clone "${repo}" "/mnt/home/${LOGIN}/dotfiles"; then
  nixos-enter --root /mnt -c "chown -R ${LOGIN}:users /home/${LOGIN}/dotfiles"
  cloned=yes
fi

echo
echo "Installed. Run 'reboot' and take the USB stick out."
if [[ -z ${cloned:-} ]]; then
  echo "There was no network, so once you have logged in, run:"
  echo "  git clone ${repo} ~/dotfiles"
fi
