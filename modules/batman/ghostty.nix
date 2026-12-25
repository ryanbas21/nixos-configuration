{ ... }: {
  users.batman.home.linux = { pkgs, ... }: {
    programs.ghostty = {
      enable = true;

      settings = {
        theme = "Catppuccin Frappe";
        font-size = 12;
      };
    };
  };
}

