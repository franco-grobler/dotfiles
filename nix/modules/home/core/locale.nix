# Language, paging and the handful of session variables that are not owned by
# any single tool.
{ lib, pkgs, ... }:
{
  home = {
    # Not LC_ALL: it overrides every other LC_* variable, so a program or a
    # one-off `LC_COLLATE=C sort` could no longer choose its own.
    sessionVariables = {
      LANG = "en_ZA.UTF-8";
      LC_CTYPE = "en_ZA.UTF-8";

      PAGER = "less -FirSwX";

      FZF_DEFAULT_COMMAND = "fd --type f --hidden --follow";
    };

    # `vm-display nix run .#...driverInteractive`. The NixOS test driver appends
    # `-nographic` to qemu whenever neither DISPLAY nor WAYLAND_DISPLAY is set,
    # which on macOS is always, so its interactive driver never opens a window.
    # Any non-empty value defeats the check. An alias, not a session variable:
    # a fake DISPLAY makes other programs believe there is an X server.
    # https://github.com/NixOS/nixpkgs/issues/390751
    shellAliases = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      vm-display = "env DISPLAY=nixpkgs-390751";
    };
  };
}
