#!/usr/bin/env bash
# Resolves which flake output this machine builds from.
#
# Host configurations are keyed by the machine's own hostname, so adding a host
# to nix/modules/{darwin,nixos}/hosts/ is all it takes for this script to find
# it. Override by exporting NIXNAME before sourcing.
set -euo pipefail

is_nixos() {
  [ -f "/etc/NIXOS" ] && return 0
  command -v nixos-version &>/dev/null && return 0
  return 1
}

# This mac's LocalHostName, without the number macOS adds (Name-2) when it sees
# the name taken on the network. The switch that puts the name back
# (darwin/system/host-name.nix) needs this script to find the host first.
darwin_host() {
  local name hosts
  name=$(scutil --get LocalHostName)
  hosts="$(dirname "${BASH_SOURCE[0]}")/../nix/modules/darwin/hosts"

  # Only when the full name has no host file and the shorter one does, so a
  # host whose real name ends in a number still finds its own.
  if [[ ! -e "${hosts}/${name}.nix" && ! -e "${hosts}/${name}" &&
    ${name} =~ ^(.+)-[0-9]+$ ]]; then
    local base="${BASH_REMATCH[1]}"
    if [[ -e "${hosts}/${base}.nix" || -e "${hosts}/${base}" ]]; then
      echo "macOS renamed this mac to ${name}; using ${base}." >&2
      name="${base}"
    fi
  fi
  echo "${name}"
}

os=$(uname -s)
case "$os" in
  Darwin)
    export NIXNAME="${NIXNAME:-$(darwin_host)}"
    export NIXCONFIG="darwinConfigurations"
    ;;
  Linux)
    host="${NIXNAME:-$(hostname -s)}"
    if is_nixos; then
      export NIXNAME="$host"
      export NIXCONFIG="nixosConfigurations"
    else
      # Not NixOS: fall back to the stand-alone home-manager output.
      export NIXNAME="${USER}@${host}"
      export NIXCONFIG="homeConfigurations"
    fi
    ;;
  *)
    echo "Unsupported OS: $os" >&2
    exit 1
    ;;
esac

# The flake attribute that builds this host, relative to nix/.
case "$NIXCONFIG" in
  darwinConfigurations) export NIXATTR=".#${NIXCONFIG}.${NIXNAME}.system" ;;
  nixosConfigurations) export NIXATTR=".#${NIXCONFIG}.${NIXNAME}.config.system.build.toplevel" ;;
  homeConfigurations) export NIXATTR=".#${NIXCONFIG}.${NIXNAME}.activationPackage" ;;
esac
