{
  config,
  inputs,
  pkgs,
  ...
}:
{
  home.sessionVariables.BAT_CONFIG_PATH = "${config.xdg.configHome}/bat/config";

  programs.bat = {
    enable = true;
    extraPackages = with pkgs.bat-extras; [
      batdiff
      batman
    ];
    config = {
      theme = "tokyonight_moon";
      style = "numbers,changes,header";
    };
    # Not bundled with bat; kept in sync with the Neovim colorscheme.
    themes.tokyonight_moon = {
      src = pkgs.vimPlugins.tokyonight-nvim;
      file = "extras/sublime/tokyonight_moon.tmTheme";
    };
    # Only the main file: upstream's embedded shell/python syntaxes use `extends`,
    # which bat cannot parse, so shebang recipe bodies are left mostly plain.
    syntaxes.just = {
      src = inputs.just-sublime;
      file = "Syntax/Just.sublime-syntax";
    };
  };
}
