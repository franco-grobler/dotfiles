set export

default:
    just --list

# Preview the notes the next release will get (.forgejo/workflows/release.yaml).
[group('Chores')]
preview-changelog:
    git cliff -r . --unreleased --bump --strip header --output -

alias nix-fmt := format

# Format every file in the repo, as the git hook and CI check it.
[group('Chores')]
[working-directory("nix")]
format:
    nix fmt

# Install the git hooks (also done automatically by entering the dev shell).
[group('Git')]
add-hooks:
    #!/usr/bin/env bash
    set -euo pipefail
    nix develop ./nix --command true
    echo "hooks installed"

# Write every 1Password SSH key to ~/.ssh/<host>/key.pub, hosts from item URLs.
[group('Git')]
ssh-keys:
    @_scripts/ssh_keys.sh

# Show which flake output this machine resolves to.
[group('Nix')]
nix-target:
    #!/usr/bin/env bash
    set -euo pipefail
    . ./_scripts/set_nix_envs.sh
    echo "${NIXCONFIG}.${NIXNAME}"

# Build this host's configuration without activating it.
[group('Nix')]
nix-build:
    @_scripts/nix_build.sh

# Show what switching would change (packages, macOS settings, Homebrew).
[group('Nix')]
nix-diff:
    @_scripts/nix_diff.sh

# Show what will change, ask, then activate this host (`--yes` skips the ask).
[group('Nix')]
nix-switch *args:
    @_scripts/nix_switch.sh {{ args }}

# Dry run: build this host and run its activation checks, without activating.
[group('Nix')]
nix-test:
    @_scripts/nix_test.sh

# Check whether a newer Determinate Nix is available (never upgrades).
[group('Nix')]
nix-upgrade-check:
    -@_scripts/nix_upgrade_check.sh

# Build every host for this system and run the nix lints.
[group('Nix')]
[working-directory("nix")]
nix-check:
    nix flake check

# Raise nix's GitHub fetch rate limit, once per machine.
[group('Nix')]
nix-token item="op://3qgfzteicksd5qcf74e5wphy7q/4hrgqattsgtiqhrvqd7l5jbese/credential":
    @_scripts/nix_token.sh "{{ item }}"

# Regenerate this machine's hardware-configuration.nix (run on the linux host).
[group('Nix')]
nix-hardware host="" root="/":
    @_scripts/nix_hardware.sh "{{ host }}" "{{ root }}"

# Update system flake lockfile and Neovim plugin lockfile.
[group('Nix')]
nix-update:
    command -v brew >/dev/null 2>&1 && brew update || true
    command -v mas >/dev/null 2>&1 && mas upgrade || true
    nix flake update --flake ./nix
    git add-and-commit nix/flake.lock "chore(nix): update nix flake lockfile" || true
    nvim --headless "+Lazy! sync" +qa
    git add-and-commit nvim/lazy-lock.json "chore(nvim): update lazy lockfile" || true

# First run on a fresh machine, before darwin-rebuild/nixos-rebuild exist.
[group('Nix')]
nix-bootstrap:
    @_scripts/nix_bootstrap.sh

# Remove symlinks left in ~/.config by the old stow setup.
[group('Nix')]
stow-clean:
    @_scripts/stow_clean.sh

# Serve the docs book with live reload.
[group('Docs')]
[working-directory("docs")]
docs:
    mdbook serve --open

# Build the docs book into docs/book/.
[group('Docs')]
[working-directory("docs")]
docs-build:
    mdbook build

# Set up Claude Code MCP servers.
[group('Dev')]
claude-setup:
    #!/usr/bin/env bash
    if command -v claude >/dev/null; then
      claude mcp list 2>/dev/null | grep -q '^figma-desktop' ||
        claude mcp add --scope user --transport http figma-desktop http://127.0.0.1:3845/mcp
      if [ -d "$HOME/Applications/FreeCAD.app" ] || command -v freecad >/dev/null; then
        # Pinned, and re-added when the pin moves. Renovate bumps it.
        freecad="freecad-mcp@0.1.34"
        if ! claude mcp list 2>/dev/null | grep '^freecad' | grep -qF "uvx $freecad "; then
          claude mcp remove --scope user freecad >/dev/null 2>&1 || true
          claude mcp add --scope user freecad -- uvx "$freecad"
        fi
      fi
    fi
