{ ... }: {
  users.batman.home.base = { ... }: {
    programs.ghostty = {
      enable = true;

      settings = {
        theme = "Catppuccin Frappe";
        font-size = 12;
      };
    };
  };
}

