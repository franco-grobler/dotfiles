# The lab package proxy: git-pkgs/proxy on the cache VM (homelab-infra ADR
# 0046, runbook docs/runbooks/package-proxy.md, "Use it from the laptop"). It
# caches OpenTofu providers, Go modules, npm packages, crates and Docker Hub
# images. It is read-only and needs no credentials, but it only resolves on the
# LAN or the VPN.
#
# Docker is not pointed at it on the macs: neither Apple's `container` nor
# socktainer documents a registry mirror. `container` can only swap its default
# registry, which would not fall back to Docker Hub.
#
# Imported by the personal profile only: work installs must not depend on it.
{ lib, pkgs, ... }:
let
  proxy = "https://pkgs.k8s.lab.bamboo.grobler.fyi";
  npmRegistry = "registry=${proxy}/npm/";

  # `cargo lab build` is `cargo build` through the proxy when it answers, and
  # plain `cargo build` when it doesn't. It asks for the crate index rather than
  # /health, which also answers when the proxy doesn't serve crates.
  cargoLab = pkgs.writeShellApplication {
    name = "cargo-lab";
    runtimeInputs = [ pkgs.curl ];
    text = ''
      # Cargo runs this as `cargo-lab lab ARGS...`.
      if [ "''${1:-}" = lab ]; then
        shift
      fi

      # Cargo sets CARGO to itself, which keeps the toolchain of `cargo +nightly lab`.
      cargo=''${CARGO:-cargo}

      if curl --fail --silent --output /dev/null --connect-timeout 1 --max-time 3 \
        '${proxy}/cargo/config.json'; then
        exec "$cargo" --config "$HOME/.cargo/lab.toml" "$@"
      fi

      echo "cargo-lab: the lab proxy isn't serving crates, using crates.io" >&2
      exec "$cargo" "$@"
    '';
  };
in
{
  home = {
    # OpenTofu. This FAILS CLOSED: with the proxy down or off the LAN, `tofu init`
    # fails rather than falling back to the public registry.
    file.".tofurc".text = ''
      # Lab package proxy (homelab-infra ADR 0046). Fails closed: off the LAN
      # `tofu init` fails. Bypass for one command:
      #   TF_CLI_CONFIG_FILE=/dev/null tofu init
      provider_installation {
        network_mirror {
          url = "${proxy}/terraform/providers/"
        }
      }
    '';

    # Cargo. Not in ~/.cargo/config.toml: Cargo has no fallback and no way to undo
    # a replaced source for one command, so every build off the LAN would fail.
    file.".cargo/lab.toml".text = ''
      # Lab package proxy (homelab-infra ADR 0046). Only read when asked for:
      #   cargo lab build    uses it when the proxy answers, else crates.io
      # Bypass for one command: plain `cargo build`, which never reads this file.
      [source.crates-io]
      replace-with = "lab"

      [source.lab]
      registry = "sparse+${proxy}/cargo/"
    '';
    packages = [ cargoLab ];

    sessionVariables = {
      # Go. Entries are separated by "|", not ",": after a "," Go moves on only on
      # a 404 or 410, so a down proxy would break every fetch. With "|" any error
      # falls through to proxy.golang.org, then direct.
      # Bypass: GOPROXY=https://proxy.golang.org,direct go ...
      #   (or `go env -u GOPROXY` if it was ever set through `go env -w`)
      GOPROXY = "${proxy}/go|https://proxy.golang.org|direct";
      GOPRIVATE = "forgejo.apps.lab.bamboo.grobler.fyi";
    };

    # npm, and pnpm and bun, which read ~/.npmrc too. This can't fall back: off the
    # LAN or with the proxy down, installs fail. ~/.npmrc is unmanaged (it holds
    # registry auth, see tweedill-npm.nix), so only the default registry line is managed
    # here. Any other unscoped `registry=` is replaced; scoped lines such as
    # @tweedill:registry= are left pointing at Forgejo. Publishing to npmjs needs
    # `--registry https://registry.npmjs.org/`, because the proxy is read-only.
    activation.packageProxyNpmrc = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      npmrc="$HOME/.npmrc"
      if ! grep -qxF '${npmRegistry}' "$npmrc" 2>/dev/null; then
        if [ -z "''${DRY_RUN:-}" ]; then
          touch "$npmrc"
          chmod 600 "$npmrc"
          tmp=$(mktemp)
          grep -v '^registry=' "$npmrc" >"$tmp" || true
          {
            cat "$tmp"
            echo '; Lab package proxy (homelab-infra ADR 0046). No fallback: off the LAN installs fail.'
            echo '; Bypass for one command: npm_config_registry=https://registry.npmjs.org/ npm install'
            echo '${npmRegistry}'
          } >"$npmrc"
          rm -f "$tmp"
        else
          echo "Would set ${npmRegistry} in $npmrc"
        fi
      fi
    '';
  };
}
