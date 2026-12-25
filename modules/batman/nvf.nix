
# Shared Neovim configuration.
{inputs, ...}: {
  users.batman.home.base = {
    imports = [inputs.nvf.homeManagerModules.nvf];

    programs.nvf = {
      enable = true;
      defaultEditor = true;
      settings.imports = [./_nvf/default.nix];
    };
  };
}
