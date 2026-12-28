# npm's side of the supply-chain settings in pnpm/config.yaml: refuse versions
# published less than a week ago. It needs the registry to send publish dates;
# npm installs anything, without a warning, from one that leaves them out.
#
# ~/.npmrc holds registries' auth, so it stays unmanaged, and a value that is
# already there wins.
{ lib, ... }:
{
  home.activation.npmReleaseAge = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if ! grep -q '^min-release-age=' "$HOME/.npmrc" 2>/dev/null; then
      run touch "$HOME/.npmrc"
      run chmod 600 "$HOME/.npmrc"
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '%s\n' 'min-release-age=7' >>"$HOME/.npmrc"
      fi
    fi
  '';
}
