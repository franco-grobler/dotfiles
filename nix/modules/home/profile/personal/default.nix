# Franco's own identity, machines and apps — across every class that needs it.
# Imported by the personal mac and the linux box; never by the work mac.
let
  identity = fromTOML (builtins.readFile ./identity.toml);
  inherit (identity) signingKey;

  # The homelab's admin key; every box below (and the router) trusts it.
  bambooAdmin = "op://Homelab/jzepxuqno3oarz7saqor542cfi"; # Bamboo Admin
  nixosKey = "op://Private/bjsy5ygf4gz2smyjddnxveq564"; # NixOs Laptop

  # Homelab machines by short name. Each answers to its alias, its FQDN and its
  # address, so whichever one you type picks up the right user and key -- the
  # key file is looked up by the name as typed (%n, see core/ssh/).
  lab = {
    router = {
      fqdn = "router.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.1";
      user = "root";
    };
    mike = {
      fqdn = "mike.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.10";
      user = "root";
    };
    norm = {
      fqdn = "norm.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.11";
      user = "root";
    };
    cliff = {
      fqdn = "cliff.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.12";
      user = "root";
    };
    sam = {
      fqdn = "sam.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.20";
      user = "root";
    };
    # A container on sam.
    shares = {
      fqdn = "shares.trusted.lab.bamboo.grobler.fyi";
      ip = "10.10.20.10";
      user = "root";
    };
    pdm = {
      fqdn = "pdm.mgmt.lab.bamboo.grobler.fyi";
      ip = "10.10.10.21";
      user = "root";
    };
    rob = {
      fqdn = "rob.lab.bamboo.grobler.fyi";
      ip = "10.10.10.23";
      user = "franco-grobler";
      # homelab-infra's scripts/kuma-tunnel.sh connects by this name.
      otherNames = [ "rob.mgmt.lab.bamboo.grobler.fyi" ];
    };
    builder = {
      fqdn = "builder.k8s.lab.bamboo.grobler.fyi";
      ip = "10.10.50.30";
      user = "dev";
    };
    cache = {
      fqdn = "cache.k8s.lab.bamboo.grobler.fyi";
      ip = "10.10.50.31";
      user = "root";
    };
    nixos = {
      fqdn = "nixos-x8664.lab.bamboo.grobler.fyi";
      ip = "10.10.20.100";
      user = "francogrobler";
    };
    # Runs coding agents: never hand it the 1Password agent or an X display,
    # stated outright so a later `Host *` or Match can't turn either on.
    agents = {
      fqdn = "agents.agents.lab.bamboo.grobler.fyi";
      ip = "10.10.60.10";
      user = "agent";
      extra = {
        forwardAgent = false;
        forwardX11 = false;
      };
    };
  };

  labNames =
    alias: m:
    [
      alias
      m.fqdn
      m.ip
    ]
    ++ (m.otherNames or [ ]);
in
{
  config,
  features,
  lib,
  pkgs,
  ...
}:
{
  # package-proxy and tweedill-npm depend on the homelab, so they are imported
  # here rather than from `code`, which the work mac also gets.
  imports = with features; [
    forgejo-cli
    package-proxy
    tweedill-npm
  ];

  programs = {
    git = {
      settings.user = {
        inherit (identity) email;
        name = "Franco Grobler";
      };

      signing.key = signingKey;
    };

    # Shell history syncs to the lab's own Atuin server (homelab-infra,
    # kubernetes/argocd/atuin), as franco-grobler: personal machines only, so
    # work history never reaches the lab. History is encrypted before it
    # leaves; a new machine needs `atuin login` with the key in 1Password.
    atuin.settings.sync_address = "https://atuin.apps.lab.bamboo.grobler.fyi";

    # Each attribute name is the `Host` pattern itself, and the address it
    # resolves to goes in `hostname`. A `host = ...` key here would be written
    # out verbatim as a `host` line, which ssh_config reads as the start of a
    # *new* block -- silently swallowing everything under it.
    ssh.settings = {
      "github.com".user = "git";
      "codeberg.org".user = "git";
      "gitlab.com".user = "git";

      bamboo = {
        hostname = "192.168.1.100";
        user = "root";
      };

      openwrt = {
        hostname = "192.168.1.1";
        user = "root";
      };

      bamboo-rescue = {
        hostname = "192.168.99.1";
        user = "root";
      };

      nixos-laptop.hostname = "192.168.10.249";

      # Not in `lab`: its FQDN and address already belong to `builder`, as dev.
      builder-root = {
        hostname = lab.builder.ip;
        user = "root";
      };
    }
    # The alias needs a hostname; the FQDN and the address already are one.
    // lib.mapAttrs (_: m: { hostname = m.fqdn; }) lab
    // lib.mapAttrs' (
      alias: m:
      lib.nameValuePair (lib.concatStringsSep " " (labNames alias m)) (
        { inherit (m) user; } // (m.extra or { })
      )
    ) lab;
  };

  # See vcs/git.nix.
  xdg.configFile."git/allowed_signers".text = ''
    ${identity.email} namespaces="git" ${signingKey}
  '';

  dotfiles = {
    # `docker context use <name>` switches between them; lab is the one in
    # use (the current context is imperative -- see container/docker-contexts.nix).
    docker.contexts = {
      # The homelab's build box.
      lab = "ssh://dev@builder.k8s.lab.bamboo.grobler.fyi";
      # Apple's `container`, through socktainer's Docker-compatible API
      # (darwin/profile/personal/). `docker --context container ...` for one
      # command without switching.
      container = "unix:///opt/homebrew/var/run/socktainer/.socktainer/container.sock";
    };

    # Homelab holds the admin key, so only these machines get it.
    ssh.vaults = [
      "Private"
      "Homelab"
    ];

    # The key each host authenticates with; see core/ssh/. 1Password items are
    # referenced by id because their titles collide with the login items.
    ssh.keys = {
      "github.com" = signingKey;
      "codeberg.org" = "op://Private/fccik27zpnnf24wx4z53wueugy"; # Codeberg
      "gitlab.com" = "op://Private/va5qrbuqdtn5u3roam7skzk4zu"; # GitLab
      openwrt = bambooAdmin;
      bamboo = bambooAdmin;
      bamboo-rescue = bambooAdmin;
      builder-root = bambooAdmin;
      nixos-laptop = nixosKey;
    }
    // lib.genAttrs (lib.concatLists (lib.mapAttrsToList labNames lab)) (
      _: bambooAdmin
    )
    # The desktop has its own key rather than the admin one.
    // lib.genAttrs (labNames "nixos" lab.nixos) (_: nixosKey);

    # The picker: sesh.toml next to this file, plus a session for every repo +
    # worktree under the roots. The schema is in terminal/sesh.
    sesh = {
      settings = lib.importTOML ./sesh.toml;
      worktreeRoots = [ "${config.home.homeDirectory}/Code/Personal" ];
    };

    # tmux session layouts for the projects that only exist on the personal
    # machines. Captured from the live sessions these replaced; see
    # terminal/tmuxinator for the schema. Shared projects (Dotfiles) live there.
    sessions = {
      "Homelab" = {
        root = "~/Code/Personal/homelab-infra/main/";
        windows = [
          { name = "editor"; }
          {
            name = "dev";
            layout = "main-vertical";
            panes = [
              "."
              "."
              "."
            ];
          }
        ];
      };

      "Personal site" = {
        root = "~/Code/Personal/franco-grobler.github.io";
        windows = [
          { name = "editor"; }
          {
            name = "dev";
            layout = "even-horizontal";
            panes = [
              "."
              "."
            ];
          }
          {
            name = "portfolio";
            root = "~/Code/Personal/porfolio";
          }
        ];
      };

    };
  };

  home.packages = with pkgs; [
    devbox
    devenv
    uv
    # sentry-cli
  ];
}
