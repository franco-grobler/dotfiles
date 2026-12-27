# Dockerfiles and compose files.
{ lib, pkgs, ... }:
{
  home.packages =
    with pkgs;
    [
      dockerfile-language-server
      docker-compose-language-service
    ]
    # hadolint, for linting through nvim-lint. On darwin it comes from
    # homebrew (darwin/homebrew.nix): the nixpkgs build keeps runtime
    # references to GHC and its library set, a ~5GB closure for one binary,
    # and justStaticExecutables fails its disallowedReferences check there.
    ++ lib.optional (!stdenv.hostPlatform.isDarwin) hadolint;
}
