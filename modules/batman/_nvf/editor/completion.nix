# Blink completion plugin, source policy, and insert-mode keybindings.
{ pkgs, lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
  vp = pkgs.vimPlugins;
in
{
  vim.lazy.plugins = {
      # The plugin exposes blink.cmp/init.lua, not a top-level blink module.
      "${vp.blink-cmp.pname}" = {
        package = vp.blink-cmp;
        event = "InsertEnter";
        setupModule = "blink.cmp";
        setupOpts = mkLuaInline ''
          {
            appearance = {
              use_nvim_cmp_as_default = false,
              kind_icons = {
                Copilot = "",
                Text = "󰉿",
                Method = "󰊕",
                Function = "󰊕",
                Constructor = "󰒓",
                Field = "󰜢",
                Variable = "󰆦",
                Property = "󰖷",
                Class = "󱡠",
                Interface = "󱡠",
                Struct = "󱡠",
                Module = "󰅩",
                Unit = "󰪚",
                Value = "󰦨",
                Enum = "󰦨",
                EnumMember = "󰦨",
                Keyword = "󰻾",
                Constant = "󰏿",
                Snippet = "󱄽",
                Color = "󰏘",
                File = "󰈔",
                Reference = "󰬲",
                Folder = "󰉋",
                Event = "󱐋",
                Operator = "󰪚",
                TypeParameter = "󰬛",
              },
            },
            signature = {
              enabled = true,
              trigger = {
                enabled = true,
                show_on_insert = true,
              },
              window = {
                show_documentation = true,
              },
            },
            completion = {
              documentation = {
                auto_show = true,
                auto_show_delay_ms = 100,
              },
              menu = {
                draw = {
                  treesitter = { "lsp" },
                  columns = {
                    { "kind_icon" },
                    { "label", "label_description", gap = 1 },
                    { "kind", "source_name", gap = 1 },
                  },
                  components = {
                    kind_icon = {
                      text = function(ctx)
                        return (ctx.kind_icon or "") .. (ctx.icon_gap or " ")
                      end,
                    },
                    kind = {
                      text = function(ctx)
                        return ctx.kind or ""
                      end,
                      highlight = "BlinkCmpKind",
                    },
                    source_name = {
                      text = function(ctx)
                        return ctx.source_name or ""
                      end,
                      highlight = "Comment",
                    },
                  },
                },
              },
            },
            cmdline = {
              enabled = false,
            },
            sources = {
              default = { "lsp", "snippets", "path", "buffer"  },
              providers = {
                lsp = {
                  score_offset = 100,
                  async = true,
                },
                snippets = {
                  score_offset = 50,
                  should_show_items = function(ctx)
                    return ctx.trigger.initial_kind ~= "trigger_character"
                  end,
                },
                buffer = {
                  score_offset = -50,
                },
              },
            },
            snippets = {
              preset = "luasnip",
              expand = function(snippet)
                require("luasnip").lsp_expand(snippet)
              end,
              active = function(filter)
                if filter and filter.direction then
                  return require("luasnip").jumpable(filter.direction)
                end
                return require("luasnip").in_snippet()
              end,
              jump = function(direction)
                require("luasnip").jump(direction)
              end,
            },
            keymap = {
              preset = "enter",
              ["<CR>"] = {
                function(cmp)
                  if cmp.is_visible() then
                    return cmp.select_and_accept()
                  end

                  if vim.fn.pumvisible() == 1 then
                    return vim.api.nvim_replace_termcodes("<C-y>", true, true, true)
                  end
                end,
                "fallback",
              },
              ["<Tab>"] = { "snippet_forward", "fallback" },
              ["<S-Tab>"] = { "snippet_backward", "fallback" },
              ["<Up>"] = { "select_prev", "fallback" },
              ["<Down>"] = { "select_next", "fallback" },
              ["<C-p>"] = { "select_prev", "fallback" },
              ["<C-n>"] = { "select_next", "fallback" },
              ["<C-b>"] = { "scroll_documentation_up", "fallback" },
              ["<C-f>"] = { "scroll_documentation_down", "fallback" },
              ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
              ["<C-e>"] = {
                function(cmp)
                  -- Preserve LuaSnip choice cycling while using <C-e> to hide
                  -- Blink's completion menu when no snippet choice is active.
                  local ls = require("luasnip")
                  if ls.choice_active() then
                    ls.change_choice(1)
                    return true
                  end
                  return cmp.hide()
                end,
                "fallback",
              },
            },
          }
        '';
      };
  };
}
