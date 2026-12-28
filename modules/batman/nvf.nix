 
# Shared Neovim configuration.
{ inputs, ... }:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  meowYarn = pkgs.vimUtils.buildVimPlugin {
    pname = "meow-yarn.nvim";
    version = "unstable-2026-09-12";
    src = inputs.meow-yarn;
    dependencies = [ pkgs.vimPlugins.nui-nvim ];
  };
  ghost = pkgs.vimUtils.buildVimPlugin {
    pname = "ghost.nvim";
    version = "unstable-2026-10-18";
    src = inputs.ghost-nvim;
  };
in
{
  users.batman.home.base = {
    imports = [ inputs.nvf.homeManagerModules.nvf ];

    programs.nvf = {
      enable = true;
      defaultEditor = true;
      settings = {
        imports = [ ./_nvf/default.nix ];

        vim.extraPlugins = {
          meow-yarn-nvim = {
            package = meowYarn;
            setup = ''require("meow.yarn").setup({})'';
          };
          better-diagnostic-virtual-text = {
            package = pkgs.vimPlugins.better-diagnostic-virtual-text;
            setup = ''require("better-diagnostic-virtual-text").setup({})'';
          };
          ghost-nvim = {
            package = ghost;
            setup = ''require("ghost").setup({})'';
          };
        };

        vim.luaConfigRC.better-diagnostic-virtual-text = ''
          -- Let better-diagnostic-virtual-text own inline diagnostic rendering.
          vim.diagnostic.config({ virtual_text = false })
        '';

        vim.keymaps = [
          {
            mode = "n";
            key = "<leader>yt";
            action = ''function() require("meow.yarn").open_tree("type_hierarchy", "supertypes") end'';
            lua = true;
            desc = "Yarn: Supertype hierarchy";
          }
          {
            mode = "n";
            key = "<leader>yT";
            action = ''function() require("meow.yarn").open_tree("type_hierarchy", "subtypes") end'';
            lua = true;
            desc = "Yarn: Subtype hierarchy";
          }
          {
            mode = "n";
            key = "<leader>yc";
            action = ''function() require("meow.yarn").open_tree("call_hierarchy", "callers") end'';
            lua = true;
            desc = "Yarn: Callers";
          }
          {
            mode = "n";
            key = "<leader>yC";
            action = ''function() require("meow.yarn").open_tree("call_hierarchy", "callees") end'';
            lua = true;
            desc = "Yarn: Callees";
          }
        ];
      };
    };
  };
}
