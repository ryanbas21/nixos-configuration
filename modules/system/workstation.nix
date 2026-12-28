# Graphical tier: display manager, desktops, printing and audio. Split out
# of nixos.modules.base so a headless host can take base without them.
# Imported by the desktop and the framework laptop.
{ mkModuleOption, ... }: {
  options.nixos.modules.workstation = mkModuleOption { key = "workstation"; };

  config.nixos.modules.workstation = { pkgs, ... }: {
    services.xserver.enable = true;

    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    programs.hyprland = {
      enable = true;
      package =
        let
          noUwsmSession = hyprland: pkgs.symlinkJoin {
            name = "hyprland-${hyprland.version}-no-uwsm-session";
            paths = [ hyprland ];
            postBuild = ''
              rm -f "$out/share/wayland-sessions/hyprland-uwsm.desktop"
            '';
          };
        in
        (noUwsmSession pkgs.hyprland) // {
          inherit (pkgs.hyprland) version;
          meta.mainProgram = "Hyprland";
          providedSessions = [ "hyprland" ];
          override = args: noUwsmSession (pkgs.hyprland.override args);
        };
    };

    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    services.printing.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    security.polkit.extraConfig = /* js */ ''
      polkit.addRule(function(action, subject) {
        if (action.id.indexOf("org.freedesktop.login1.suspend") == 0
            && subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

    };
  };
}
