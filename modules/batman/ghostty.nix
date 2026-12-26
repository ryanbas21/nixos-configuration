{ ... }: {
  users.batman.home.base = { pkgs, ... }: {
    programs.ghostty = {
      enable = true;
      package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

      settings = {
        theme = "Catppuccin Frappe";
        font-size = 12;
      };
    };
  };
}
