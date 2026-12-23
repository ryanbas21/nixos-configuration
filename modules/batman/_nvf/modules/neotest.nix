# Neotest plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.extraPlugins = {
    neotest-elixir.package = vp.neotest-elixir.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
    neotest-haskell.package = vp.neotest-haskell.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
    neotest-jest.package = vp.neotest-jest.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
    neotest-playwright.package = vp.neotest-playwright.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
    neotest-vitest.package = vp.neotest-vitest.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
  };
  vim.lazy.plugins = {
# ---- neotest
      "${vp.neotest.pname}" = {
        package = vp.neotest;
        cmd = "Neotest";
        after = ''
          require("neotest").setup {
            status = {
              virtual_text = true,
              signs = true,
            },
            icons = {
              expanded = "";
              child_prefix = "";
              child_indent = "";
              final_child_prefix = "";
              non_collapsible = "";
              collapsed = "";
              passed = "";
              running = "";
              failed = "";
              unknown = "";
            },
            quickfix = {
              open = function()
                vim.cmd "Trouble quickfix"
              end,
              enabled = false,
            },
            adapters = {
              require "neotest-haskell" {
                build_tools = { "stack", "cabal" },
                frameworks = { "tasty", "hspec", "sydtest" },
              },
              require "neotest-vitest" {
                env = { CI = true },
                filter_dir = function(name, rel_path, root)
                  return name ~= "node_modules"
                end,
              },
              require "neotest-elixir",
              require "neotest-jest" {},
              require("neotest-playwright").adapter {
                options = {
                  persist_project_selection = true,
                  enable_dynamic_test_discovery = true,
                  preset = "none",
                  experimental = {
                    telescope = {
                      enabled = false,
                    },
                  },
                },
              },
            },
          }
        '';
        keys = [
          {
            key = "<leader>tf";
            mode = "n";
            action = ''function() require("neotest").run.run(vim.fn.expand "%") end'';
            lua = true;
            desc = "Run File";
          }
          {
            key = "<leader>tt";
            mode = "n";
            action = ''function() require("neotest").run.run(vim.uv.cwd()) end'';
            lua = true;
            desc = "Run All Test Files";
          }
          {
            key = "<leader>tr";
            mode = "n";
            action = ''function() require("neotest").run.run() end'';
            lua = true;
            desc = "Run Nearest";
          }
          {
            key = "<leader>tl";
            mode = "n";
            action = ''function() require("neotest").run.run_last() end'';
            lua = true;
            desc = "Run Last";
          }
          {
            key = "<leader>ts";
            mode = "n";
            action = ''function() require("neotest").summary.toggle() end'';
            lua = true;
            desc = "Toggle Summary";
          }
          {
            key = "<leader>to";
            mode = "n";
            action = ''function() require("neotest").output.open { enter = true, auto_close = true } end'';
            lua = true;
            desc = "Show Output";
          }
          {
            key = "<leader>tO";
            mode = "n";
            action = ''function() require("neotest").output_panel.toggle() end'';
            lua = true;
            desc = "Toggle Output Panel";
          }
          {
            key = "<leader>tS";
            mode = "n";
            action = ''function() require("neotest").run.stop() end'';
            lua = true;
            desc = "Stop";
          }
          {
            key = "<leader>tw";
            mode = "n";
            action = ''function() require("neotest").watch.toggle(vim.fn.expand "%") end'';
            lua = true;
            desc = "Toggle Watch";
          }
        ];
      };
  };
}
