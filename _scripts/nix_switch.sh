#!/usr/bin/env bash
# Activates this host's configuration, after showing what it will change
# (nix_diff.sh) and asking.
#
# Usage: nix_switch.sh [--yes]
#   --yes  skip the question; required when there is no terminal to ask on.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "${root}/_scripts/set_nix_envs.sh"
cd "${root}/nix"

yes=false
case "${1:-}" in
  "") ;;
  -y | --yes) yes=true ;;
  *)
    echo "usage: $0 [--yes]" >&2
    exit 2
    ;;
esac

echo "Building ${NIXCONFIG}.${NIXNAME}"
new=$(nix build --no-link --print-out-paths "${NIXATTR}")
echo
"${root}/_scripts/nix_diff.sh" "${new}"
echo

if [ "${yes}" = false ]; then
  if [ ! -t 0 ]; then
    echo "No terminal to ask on; rerun with --yes to switch without asking." >&2
    exit 1
  fi
  read -r -p "Switch to this configuration? [y/N] " answer
  case "${answer}" in
    y | Y | yes) ;;
    *)
      echo "Not switched."
      exit 1
      ;;
  esac
fi

echo "Switching to ${NIXCONFIG}.${NIXNAME}"
# These evaluate the flake again; that is a cache hit and lands on the same
# store path as long as the tree is not edited between the build and here.
case "${NIXCONFIG}" in
  darwinConfigurations) sudo darwin-rebuild switch --flake ".#${NIXNAME}" ;;
  nixosConfigurations) sudo nixos-rebuild switch --flake ".#${NIXNAME}" ;;
  homeConfigurations) home-manager switch --flake ".#${NIXNAME}" ;;
esac

if [ "${NIXCONFIG}" != homeConfigurations ] &&
  [ "$(readlink -f /run/current-system)" != "${new}" ]; then
  echo "warning: the active system is not the one previewed above;" \
    "the tree changed during the switch." >&2
fi

# Determinate Nix is installed outside the flake, so a switch never updates
# it. Only nag, and only when behind; the upgrade restarts the daemon.
if [ "${NIXCONFIG}" = darwinConfigurations ]; then
  if ! notice=$("${root}/_scripts/nix_upgrade_check.sh"); then
    echo
    echo "${notice}"
  fi
fi
