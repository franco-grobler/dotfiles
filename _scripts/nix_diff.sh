#!/usr/bin/env bash
# Shows what switching to this host's configuration would change, without
# activating it: package versions (nvd) and, on darwin, macOS settings
# (nix_defaults_diff.py).
#
# Usage: nix_diff.sh [built-system-path]
# With no path it builds this host first; nix_switch.sh passes the path it
# already built.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "${root}/_scripts/set_nix_envs.sh"
cd "${root}/nix"

if [ "${NIXCONFIG}" = homeConfigurations ]; then
  current="${XDG_STATE_HOME:-${HOME}/.local/state}/nix/profiles/home-manager"
else
  current=/run/current-system
fi

new="${1:-}"
if [ -z "${new}" ]; then
  echo "Building ${NIXCONFIG}.${NIXNAME}" >&2
  new=$(nix build --no-link --print-out-paths "${NIXATTR}")
fi

if [ ! -e "${current}" ]; then
  echo "Nothing active yet (no ${current}), so everything is new."
  exit 0
fi

echo "── Packages ──"
if command -v nvd >/dev/null; then
  nvd diff "${current}" "${new}"
else
  # Before the first switch nvd (home/core/nix-tools.nix) is not installed yet.
  nix store diff-closures "${current}" "${new}"
fi

if [ "${NIXCONFIG}" = darwinConfigurations ]; then
  echo
  echo "── macOS settings ──"
  # On a mac without the Command Line Tools /usr/bin/python3 is only a stub
  # that offers to install them, so check that it actually runs.
  if python3 -c '' 2>/dev/null; then
    python3 "${root}/_scripts/nix_defaults_diff.py" "${new}"
  else
    nix shell nixpkgs#python3 --command python3 "${root}/_scripts/nix_defaults_diff.py" "${new}"
  fi

  # Activation runs `brew bundle --force-cleanup` on a generated Brewfile, so
  # with homebrew.onActivation.cleanup = "uninstall" a switch can remove apps.
  # `check` lists what it would install, `cleanup` without --force what it
  # would remove; neither changes anything.
  echo
  echo "── Homebrew ──"
  brewfile=$(grep -o "brew bundle --file='[^']*'" "${new}/activate" | sed "s/.*--file='//; s/'\$//" || true)
  if [ -z "${brewfile}" ] || [ ! -x /opt/homebrew/bin/brew ]; then
    echo "Not checked (no Brewfile in this build, or Homebrew not installed)."
  else
    export HOMEBREW_NO_AUTO_UPDATE=1
    installs=$(/opt/homebrew/bin/brew bundle check --file="${brewfile}" --verbose --no-upgrade 2>&1 | grep '^→' || true)
    removals=$(/opt/homebrew/bin/brew bundle cleanup --file="${brewfile}" 2>&1 | grep -v '^Run ' || true)
    [ -n "${installs}" ] && echo "${installs}"
    [ -n "${removals}" ] && echo "${removals}"
    [ -z "${installs}${removals}" ] && echo "Nothing to install or remove."
    echo "(Outdated formulae and casks are upgraded as well; those are not listed.)"
  fi
fi
