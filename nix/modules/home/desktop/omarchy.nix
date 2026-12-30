# Omarchy-style helpers: keybinding cheatsheet and system menu.
#
# Both are plain Walker dmenu wrappers so they follow the Tokyo Night Walker
# theme with no extra styling. Keybindings live in
# hyprland/hyprland.lua:
#   Super+Shift+/        -> omarchy-show-keybindings
#   Super+Alt+Space      -> omarchy-menu (also the Waybar logo click)
{ pkgs, ... }:
let
  showKeybindings = pkgs.writeShellScriptBin "omarchy-show-keybindings" ''
    set -euo pipefail
    # Mouse binds have no key worth looking up. modmask is a bit per modifier.
    hyprctl binds -j |
      ${pkgs.jq}/bin/jq -r '
        def mod($bit; $name): if (.modmask / $bit | floor) % 2 == 1 then $name else empty end;
        .[] | select(.has_description and .mouse == false)
        | ([mod(64; "Super"), mod(4; "Ctrl"), mod(8; "Alt"), mod(1; "Shift"), .key] | join(" + "))
          + "  →  " + .description
      ' |
      walker --dmenu --placeholder "Hyprland Keybindings…"
  '';

  menu = pkgs.writeShellScriptBin "omarchy-menu" ''
    set -euo pipefail
    choice=$(printf '%s\n' \
      "Launcher (Super+Space)" \
      "Keybindings (Super+Shift+/)" \
      "Clipboard (Ctrl+Super+V)" \
      "Screenshot region" \
      "Screenshot window" \
      "Screenshot output" \
      "Colour picker" \
      "Toggle waybar" \
      "Lock (Super+Esc)" \
      "Exit Hyprland (Super+Shift+Esc)" \
      "Reboot (Super+Ctrl+Esc)" \
      "Power off (Super+Shift+Ctrl+Esc)" \
      | walker --dmenu --placeholder "Omarchy…")

    case "$choice" in
      "Launcher"*) walker ;;
      "Keybindings"*) omarchy-show-keybindings ;;
      "Clipboard"*) ghostty --class clipse -e clipse ;;
      "Screenshot region") hyprshot -m region ;;
      "Screenshot window") hyprshot -m window ;;
      "Screenshot output") hyprshot -m output ;;
      "Colour picker") hyprpicker -a ;;
      "Toggle waybar") pkill -SIGUSR1 waybar ;;
      "Lock"*) hyprlock ;;
      "Exit"*) hyprctl dispatch 'hl.dsp.exit()' ;;
      "Reboot"*) reboot ;;
      "Power off"*) systemctl poweroff ;;
      *) exit 0 ;;
    esac
  '';
in
{
  home.packages = [
    showKeybindings
    menu
  ];
}
