# The nix lints, as a `nix flake check` output.
#
# git-hooks.nix used to contribute a `pre-commit-check` derivation, so CI got
# statix and deadnix for free alongside the hooks. prek runs the hooks but
# builds nothing, so the same lints are a check of their own here -- CI gates
# on them without having to install a hook or run prek.
#
# nixf-diagnose is how nixd takes part: nixd is only a language server, and
# this is the CLI for nixf, the analysis library its diagnostics come from.
#
# Scoped to `nix/`, which is as far as a pure evaluation can see: the repo root
# is outside the flake's source. The installed hook covers the whole repo,
# because it runs against the real git root. Formatting is not checked here --
# CI runs `nix fmt -- --ci` for that, over the whole repo rather than this
# subset.
#
# hardware-configuration.nix is left out, here and in the hooks: it is generated,
# and what nixos-generate-config writes doesn't pass.
{
  perSystem =
    { pkgs, ... }:
    {
      checks.lints = pkgs.runCommand "nix-lints" { } ''
        cd ${../..}
        ${pkgs.statix}/bin/statix check --ignore '**/hardware-configuration.nix'
        ${pkgs.deadnix}/bin/deadnix --no-lambda-pattern-names --fail
        find . -name '*.nix' ! -name hardware-configuration.nix -exec ${pkgs.nixf-diagnose}/bin/nixf-diagnose {} +
        touch $out
      '';
    };
}
