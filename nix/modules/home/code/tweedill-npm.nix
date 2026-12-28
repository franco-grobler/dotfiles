# The private @tweedill npm scope. Imported by the personal profile only, so the
# work mac never gets the registry or the token reference.
{ lib, ... }:
let
  # Private @tweedill/* packages live on the homelab Forgejo. The scope mapping
  # and its auth both go in ~/.npmrc, so every project resolves them.
  tweedillRegistry = "//forgejo.apps.lab.bamboo.grobler.fyi/api/packages/tweedill/npm/";

  # npm, npx, pnpm and pnpx get the token only when they need the registry: an
  # install-like subcommand, or a mention of @tweedill. It is read on first use
  # and kept in a variable that is not exported, so op prompts once per shell and
  # `npm run`, or anything else started from here, never sees it. If op fails, the
  # reference stays and the command still runs, just without the private scope.
  opWrappers = ''
    __tweedill_npm() {
      local arg needed=
      for arg in "$@"; do
        case "$arg" in
          install|i|ci|add|update|up|upgrade|outdated|view|info|audit|dedupe|fetch|*@tweedill/*)
            needed=1
            ;;
        esac
      done
      if [ -z "$needed" ]; then
        command "$@"
        return
      fi
      case "''${__tweedill_npm_token:=$TWEEDILL_NPM_TOKEN}" in
        op://*)
          if ! __tweedill_npm_token=$(op read "$TWEEDILL_NPM_TOKEN"); then
            __tweedill_npm_token=
            echo "op: could not read TWEEDILL_NPM_TOKEN; @tweedill/* will 401" >&2
          fi
          ;;
      esac
      TWEEDILL_NPM_TOKEN="''${__tweedill_npm_token:-$TWEEDILL_NPM_TOKEN}" command "$@"
    }
    npm() { __tweedill_npm npm "$@"; }
    npx() { __tweedill_npm npx "$@"; }
    pnpm() { __tweedill_npm pnpm "$@"; }
    pnpx() { __tweedill_npm pnpx "$@"; }
  '';
in
{
  home = {
    # Always set, even before it is resolved: npm refuses to load an .npmrc that
    # names an undefined variable, which would break plain public installs run
    # outside the wrappers (editors, scripts).
    sessionVariables.TWEEDILL_NPM_TOKEN = "op://bamboo/Tweedill npm read/password";

    # ~/.npmrc holds other registries' auth, so leave it unmanaged and only make
    # sure the lines are there. The auth keeps the literal ${TWEEDILL_NPM_TOKEN}:
    # npm and pnpm expand it at read time, so the token never touches disk.
    activation.tweedillNpmrc = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      for line in \
        '@tweedill:registry=https:${tweedillRegistry}' \
        '${tweedillRegistry}:_authToken=''${TWEEDILL_NPM_TOKEN}' \
        'min-release-age-exclude[]=@tweedill/*'; do
        if ! grep -qxF "$line" "$HOME/.npmrc" 2>/dev/null; then
          run touch "$HOME/.npmrc"
          run chmod 600 "$HOME/.npmrc"
          if [ -z "''${DRY_RUN:-}" ]; then
            printf '%s\n' "$line" >>"$HOME/.npmrc"
          fi
        fi
      done
    '';
  };

  programs = {
    zsh.initContent = opWrappers;
    bash.initExtra = opWrappers;
  };
}
