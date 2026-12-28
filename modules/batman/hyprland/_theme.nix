# Everforest palette and icon helpers shared by the Hyprland modules.
# The underscore keeps import-tree from loading this as a module.
rec {
  # Everforest (medium, dark) palette, single source for the hypr
  # conf, hyprlock, waybar and wofi styling below. Values are the
  # rice's hypr/colors/everforest.conf (alpha-prefixed 0xRRGGBBAA
  # form only where Hyprland wants it; CSS spots use the # form).
  everforest = rec {
    bg_dim = "232a2e";
    bg0 = "2d353b";
    bg1 = "343f44";
    bg2 = "3d484d";
    bg3 = "475258";
    bg4 = "4f585e";
    bg5 = "56635f";
    bg_red = "514045";
    fg = "d3c6aa";
    red = "e67e80";
    orange = "e69875";
    yellow = "dbbc7f";
    green = "a7c080";
    aqua = "83c092";
    blue = "7fbbb3";
    purple = "d699b6";
    grey0 = "7a8478";
    grey1 = "859289";
    grey2 = "9da9a0";
    # The accent the rice draws under bar and launcher (a darker
    # everforest-yellow; it reads as a drop shadow on the light bg).
    accent = "7d6a40";
  };

  # Icon glyphs for waybar/wofi/the power menu: FontAwesome
  # private-use codepoints, all present in JetBrainsMono Nerd Font.
  # They are written as JSON \u escapes and decoded here because
  # PUA characters are easy to lose in editor/tooling transit — the
  # first cut of this file shipped empty format strings, which waybar
  # renders as an absent module (the invisible power button).
  glyph = code: builtins.fromJSON ''"\u${code}"'';

  # everforest hex + opaque alpha, as an rgba() color string.
  rgba = c: "rgba(${c}ff)";
}
