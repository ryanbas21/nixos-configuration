# Shell scripts behind the keybinds and the bar (manual import).
{ lib, pkgs }:
let
  inherit (import ./_theme.nix) glyph;
in
rec {
  # The rice's switch-layout behaviour, reduced to what stock
  # Hyprland offers: xmonad's NextLayout (M-e) cycled
  # Tall/Mirror/Tabbed/Accordion; Hyprland only has two real
  # layouts (master ≈ xmonad Tall, dwindle = spiral), so M-e
  # toggles between them. `hyprctl keyword` changes are runtime
  # only — a config reload (M-S-r) resets to master, which is fine
  # for a toggle.
  cycleLayout = pkgs.writeShellScript "hypr-cycle-layout" ''
    current=$(hyprctl getoption general:layout -j | ${lib.getExe pkgs.jq} -r '.str')
    if [ "$current" = "dwindle" ]; then
      hyprctl keyword general:layout master
    else
      hyprctl keyword general:layout dwindle
    fi
  '';

  # The rice's wofi power menu, minus the rofi-theme plumbing: a
  # plain wofi --dmenu list. `hyprctl dispatch exit` lands back on
  # SDDM, where the Plasma session stays one click away.
  powerMenu = pkgs.writeShellScript "hypr-powermenu" ''
    entry=$(printf '%s\n' '${glyph "f023"} Lock' '${glyph "f08b"} Log out' '${glyph "f186"} Suspend' '${glyph "f021"} Reboot' '${glyph "f011"} Shutdown' \
      | wofi --dmenu --prompt 'Power' -i)
    case "$entry" in
      *Lock*)     hyprlock ;;
      *Log*)      hyprctl dispatch 'hl.dsp.exit()' ;;
      *Suspend*)  systemctl suspend ;;
      *Reboot*)   systemctl reboot ;;
      *Shutdown*) systemctl poweroff ;;
    esac
  '';

  # grim+slurp screenshots replacing xmonad's flameshot binds
  # (F12 region / Shift+F12 full). Both copy to the clipboard and
  # drop a file under ~/Pictures/Screenshots, reported through
  # dunst (notify-send).
  screenshot =
    kind:
    pkgs.writeShellScript "hypr-shot-${kind}" ''
      dir="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"
      file="$dir/Screenshot_$(date +%Y-%m-%d_%H%M%S).png"
      ${
        if kind == "region" then ''grim -g "$(slurp)" "$file"'' else ''grim "$file"''
      } && wl-copy < "$file" \
        && notify-send -t 2000 "Screenshot" "Saved to $file"
    '';
}
