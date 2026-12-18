#!/usr/bin/env bash
# Builds this host's configuration without activating it.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "${root}/_scripts/set_nix_envs.sh"
cd "${root}/nix"

nix build "${NIXATTR}"
