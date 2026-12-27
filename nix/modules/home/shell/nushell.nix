{
  programs.nushell = {
    enable = true;
    # The default until stateVersion 26.11. `true` hands env.nu to
    # home-manager.
    loadSessionVariables = false;
  };
}
