# hyprpaper, gammastep and dunst, configured as plain files.
{ inputs, ... }:

{
  users.batman.home.nixos =
    { ... }:
    let
      inherit (import ./_theme.nix) everforest;
      wallpaper = "${inputs.summer-day-and-night}/wallpapers/summer-night.png";
    in
    {
      xdg.configFile = {
        "hypr/hyprpaper.conf".text = ''
          # hyprpaper 0.8 was rewritten on hyprtoolkit and broke the
          # old grammar: `preload`/`wallpaper = ,path` lines are now
          # unknown keys ("Config has errors", no wallpaper, monitor
          # left with "no target"). Wallpapers are anonymous wallpaper
          # {} blocks; the empty monitor is still the all-monitors
          # wildcard, and fit_mode is cover by default.
          wallpaper {
            monitor =
            fit_mode = cover
            path = ${wallpaper}
          }

          splash = false
        '';

        "gammastep/config.ini".text = ''
          [general]
          temp-day=5500
          temp-night=3700
          transition=1
          location-provider=manual
          [manual]
          lat=39.7392
          lon=-104.9903
        '';

        # dunst, everforest-flavoured: top-right, clear of the bar.
        "dunst/dunstrc".text = ''
          [global]
            origin = top-right
            offset = 20x60
            width = 350
            gap_size = 6
            padding = 12
            frame_width = 2
            corner_radius = 10
            frame_color = "#${everforest.accent}"
            separator_color = frame
            font = JetBrainsMono Nerd Font 11
            icon_position = left
            timeout = 5

          [urgency_low]
            background = "#${everforest.bg0}"
            foreground = "#${everforest.fg}"

          [urgency_normal]
            background = "#${everforest.bg0}"
            foreground = "#${everforest.fg}"

          [urgency_critical]
            background = "#${everforest.bg_red}"
            foreground = "#${everforest.red}"
            frame_color = "#${everforest.red}"
        '';
      };
    };
}
