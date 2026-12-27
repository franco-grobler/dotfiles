# Rust: rustup, plus a cargo config that sends every project's build output
# to one shared target directory.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  adapter = pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter;

  # On macOS it launches programs through Apple's debugserver, which nixpkgs
  # looks for in Xcode. These macs only have the Command Line Tools, which
  # Homebrew needs anyway and which ship the same one.
  codelldb =
    if pkgs.stdenv.hostPlatform.isDarwin then
      pkgs.writeShellScriptBin "codelldb" ''
        export LLDB_DEBUGSERVER_PATH="''${LLDB_DEBUGSERVER_PATH-/Library/Developer/CommandLineTools/Library/PrivateFrameworks/LLDB.framework/Versions/A/Resources/debugserver}"
        exec ${lib.getExe' adapter "codelldb"} "$@"
      ''
    else
      adapter;
in
{
  programs.cargo = {
    enable = true;
    # rustup provides cargo, and the rest of the toolchain with it --
    # rust-analyzer included -- so the module only writes the config.
    package = null;

    settings = {
      # With a target/ per project, every project compiles and stores its own
      # copy of each dependency, and those copies add up to many GB. With a
      # single target-dir, a crate built once at the same version, features and
      # profile is reused by every project. The tradeoffs: binaries end up in
      # ~/.cache/cargo/target/<profile>/ instead of ./target/<profile>/, two
      # cargo builds running at once wait on each other's lock, and `cargo
      # clean` empties the cache for every project. A project can opt out with
      # its own .cargo/config.toml, which takes precedence over this file.
      build.target-dir = "${config.xdg.cacheHome}/cargo/target";

      # Debug info is the largest part of a debug build. Line tables are enough
      # for file:line in backtraces and panics; stepping through with a
      # debugger and inspecting variables needs full debug info. Profile
      # settings in a config file beat Cargo.toml, so ask for it with
      # CARGO_PROFILE_DEV_DEBUG=true, or with `[profile.dev] debug = true` in
      # the project's .cargo/config.toml.
      profile.dev.debug = "line-tables-only";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      # C code in build scripts is compiled with Homebrew's LLVM. Set here, not
      # in the shell, so only cargo sees it. A CC or AR that is already in the
      # environment, such as a dev shell's, still wins.
      env = {
        CC = "/opt/homebrew/opt/llvm/bin/clang";
        AR = "/opt/homebrew/opt/llvm/bin/llvm-ar";
      };
    };
  };

  home.packages = with pkgs; [
    rustup

    # The shared target-dir keeps every dependency version ever built, so it
    # only grows. `justg cargo-sweep` deletes what has not been used lately.
    cargo-sweep

    # codelldb, the debugger for Rust and for C/C++ (nvim/lua/plugins/lang/c.lua).
    codelldb
  ];
}
