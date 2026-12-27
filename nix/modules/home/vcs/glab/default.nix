{
  pkgs,
  config,
  lib,
  ...
}:
let
  glab = lib.getExe pkgs.glab;
  aliases = "${config.dotfiles.root}/nix/modules/home/vcs/glab/aliases.yml";
in
{
  home = {
    packages = [ pkgs.glab ];

    # glab writes auth state (user, OAuth expiry, keyring fallback tokens) into
    # config.yml, so leave it unmanaged and only seed preferences.
    activation.glabConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # glab refuses to run unless aliases.yml is 600, but git checks files out
      # as 644, so a fresh clone would break every glab call below.
      run chmod 600 ${lib.escapeShellArg aliases}
      run ${glab} config set --global git_protocol ssh
      run ${glab} config set --global editor nvim
      run ${glab} config set --global glamour_style dark
      # Version is pinned by nix, and extra binaries should come from nix too.
      run ${glab} config set --global check_update false
      run ${glab} config set --global show_whats_new false
      run ${glab} config set --global duo_cli_auto_download false
      run ${glab} config set --global orbit_cli_auto_download false
    '';
  };

  xdg.configFile."glab-cli/aliases.yml".source =
    config.lib.file.mkOutOfStoreSymlink aliases;

}
