{
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    settings = fromTOML (builtins.readFile ./starship.toml);
  };
}
