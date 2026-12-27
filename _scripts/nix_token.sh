#!/usr/bin/env bash
# Raises nix's GitHub fetch rate limit, once per machine.
#
# Usage: nix_token.sh <op:// reference to the token>
#
# Only the access-tokens line is replaced; other settings are kept.
# Written to the user's nix.conf, outside the repo, so it is never committed.
set -euo pipefail
item="${1:?usage: nix_token.sh <op://reference>}"

command -v op >/dev/null || {
  echo "1Password CLI not found" >&2
  exit 1
}
conf="${XDG_CONFIG_HOME:-$HOME/.config}/nix/nix.conf"
mkdir -p "$(dirname "$conf")"
umask 077
# Read first, on its own line: a failed `op` inside printf's arguments would not
# stop the script, and an empty token would replace a working one.
token=$(op read "${item}")
[[ -n ${token} ]] || {
  echo "1Password returned an empty token; $conf is unchanged" >&2
  exit 1
}

tmp=$(mktemp "${conf}.XXXXXX")
trap 'rm -f "$tmp"' EXIT
if [[ -f $conf ]]; then
  sed '/^[[:space:]]*access-tokens[[:space:]]*=/d' "$conf" >"$tmp"
fi
printf 'access-tokens = github.com=%s\n' "${token}" >>"$tmp"
mv "$tmp" "$conf"
echo "wrote $conf"
nix config show access-tokens | sed 's/=.*/= <set>/'
