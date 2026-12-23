#!/usr/bin/env python3
"""Usage: python3 fix_nvim.py path/to/nvf.nix
All-or-nothing: writes only if every edit matches exactly the expected count."""
import re, sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()
failed = []

def edit(label, old, new, count=1):
    """Match `old` literally, ignoring differences in whitespace."""
    global src
    pat = r"\s+".join(map(re.escape, old.split()))
    out, n = re.subn(pat, lambda m: new, src)
    if n != count:
        failed.append(f"{label}: expected {count}, found {n}")
    else:
        src = out

# --- broken things
edit("hoogle key",
     '''key = "<leader>hs"; action = "function() require('haskell-tools').hoogle''',
     '''key = "<leader>hh";
        action = "function() require('haskell-tools').hoogle''')
edit("mcphub delay", "60 * 10 * 000", "60 * 10 * 1000")
edit("canola C-q", '["C-q"]', '["<C-q>"]')
edit("hls", '"hls"\n', "")
edit("mouse handler", "vim.o.mousemoveevent = true", "")
edit("mouse option", "viAlias = true;",
     "viAlias = true;\n    options.mousemoveevent = true;")
edit("gleam", '"gleam format"', '"gleam"')
edit("luaformatter ft", 'lua = [ "luaformatter" "stylua" ];', 'lua = [ "stylua" ];')
edit("luaformatter pkg", "stylua luaformatter", "stylua")
edit("lint angular", 'angular = [ "eslint_d" ];', 'htmlangular = [ "eslint_d" ];')
edit("lint bash", 'bash = [ "bash" ];', 'sh = [ "bash" ];')
edit("lint git", 'git = [ "gitlint" ];', 'gitcommit = [ "gitlint" ];')
edit("lint eslint_d", 'eslint_d = [ "eslint_d" ];', "")

# --- one formatter per project
web = """mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }''"""
for ft in ("typescript", "javascript"):
    edit(ft, f'{ft} = [ "eslint_d" "dprint" "prettierd" "biome" ];', f"{ft} = {web};")
for ft in ("typescriptreact", "javascriptreact"):
    edit(ft, f'{ft} = [ "prettierd" "biome" ];', f"{ft} = {web};")
edit("json", 'json = [ "eslint_d" "prettierd" ];', f"json = {web};")
edit("html", 'html = [ "prettierd" "prettier" "biome" ];',
     """html = mkLuaInline ''{ "prettierd", "prettier", "biome", stop_after_first = true }'';""")
edit("require_cwd", "# verbatim formatters_by_ft from the old conform spec",
     """formatters = {
            dprint.require_cwd = true;
            biome.require_cwd = true;
            prettierd.require_cwd = true;
            prettier.require_cwd = true;
          };""")

# --- ts_ls for Effect projects, tsgo for everything else
edit("ts split", "vim.lsp.enable({$",
     """local function ts_root(want_effect)
            return function(bufnr, on_dir)
              local root = vim.fs.root(bufnr, {
                { "pnpm-lock.yaml", "package-lock.json", "yarn.lock", "bun.lock", "bun.lockb" },
                { ".git" },
              }) or vim.fn.getcwd()
              local effect = vim.uv.fs_stat(root .. "/node_modules/@effect/language-service") ~= nil
              if effect == want_effect then
                on_dir(root)
              end
            end
          end
          vim.lsp.config("ts_ls", { root_dir = ts_root(true) })
          vim.lsp.config("tsgo", { root_dir = ts_root(false) })
          vim.lsp.enable({$""")

# --- theme and notification pile-up
edit("catppuccin", 'theme = { enable = true; name = "catppuccin"; style = "mocha"; transparent = false; };', "")
edit("snacks notifier", "notifier.enabled = true;", "notifier.enabled = false;")
edit("fidget", "fidget-nvim.enable = true;", "fidget-nvim.enable = false;")

# --- keymaps
edit("term esc", '''vim.keymap.set("t", "<esc>",''', '''vim.keymap.set("t", "<esc><esc>",''')
for key, cmd in (("jk", r"[[<C-\><C-n>]]"), ("<C-k>", "[[<Cmd>wincmd k<CR>]]"),
                 ("<C-l>", "[[<Cmd>wincmd l<CR>]]")):
    edit("term " + key, f'vim.keymap.set("t", "{key}", {cmd}, opts)', "")
edit("diffview open", 'key = "dv";', 'key = "<leader>gd";')
edit("diffview close", 'key = "dc";', 'key = "<leader>gD";')
edit("overseer run", 'key = "<D-r>";', 'key = "<leader>or";')
edit("overseer toggle", 'key = "<D-S-r>";', 'key = "<leader>ot";')
edit("toggleterm", 'key = "<D-t>";', 'key = "<leader>tm";')

# --- security and dead weight
edit("auto_approve", "auto_approve = true,", "auto_approve = false,")
edit("FixCursorHold", "FixCursorHold-nvim.package = vp.FixCursorHold-nvim;", "")
edit("lspkind", "lspkind-nvim.package = vp.lspkind-nvim;", "")
edit("blink dict", "blink-cmp-dictionary.package = vp.blink-cmp-dictionary;", "")

if failed:
    sys.exit("Nothing written:\n  " + "\n  ".join(failed))
open(path, "w", encoding="utf-8").write(src)
print("All edits applied. Review with: git diff")
