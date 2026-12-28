# wofi launcher and menu styling.
{ ... }:

{
  users.batman.home.nixos =
    { ... }:
    let
      inherit (import ./_theme.nix) everforest;
    in
    {
      xdg.configFile = {
        # wofi auto-loads config + style.css from ~/.config/wofi.
        "wofi/config".text = ''
          mode=drun
          allow_images=true
          image_size=40
          term=ghostty
          insensitive=true
          location=center
          no_actions=true
          prompt=Search
          width=600
          height=500
        '';

        "wofi/style.css".text = with everforest; ''
          @define-color bg_dim #${bg_dim};
          @define-color bg0 #${bg0};
          @define-color fg #${fg};
          @define-color green #${green};
          @define-color accent #${accent};

          * {
            font-family: JetBrainsMono Nerd Font, FontAwesome;
            font-size: 17px;
            border: none;
            border-radius: 10px;
          }

          window {
            margin: 0px;
            background-color: @fg;
            color: @bg0;
            border-radius: 15px;
            border-bottom: 5px solid @accent;
          }

          #input {
            background-color: @green;
            color: @bg0;
            margin: 15px;
            padding: 10px;
            border-bottom: 5px solid #556a35;
          }

          #inner-box {
            margin: 20px;
            background-color: transparent;
          }

          #entry {
            padding: 10px;
          }

          #entry:selected {
            background-color: @bg0;
            color: @fg;
            border-bottom: 5px solid #161a1d;
          }

          #text {
            margin-left: 15px;
            margin-right: 15px;
          }
        '';
      };
    };
}
