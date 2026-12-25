# Shared nvf (Neovim) configuration for Linux and macOS.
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
