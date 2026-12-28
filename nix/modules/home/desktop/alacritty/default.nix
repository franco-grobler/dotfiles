{ pkgs, ... }:
{
  home.packages = [ pkgs.alacritty ];
  xdg.configFile = {
    "alacritty/alacritty.toml".source = ./alacritty.toml;
    # Kept in sync with the Neovim colorscheme, like core/bat.nix.
    "alacritty/themes/tokyonight_moon.toml".source =
      "${pkgs.vimPlugins.tokyonight-nvim}/extras/alacritty/tokyonight_moon.toml";
  };
}
