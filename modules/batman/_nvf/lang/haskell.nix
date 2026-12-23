# Haskell toolchain, language services, plugins, and buffer-local mappings.
{ pkgs, lib, ... }:
let
  vp = pkgs.vimPlugins;
  inherit (lib.generators) mkLuaInline;
in
{
  vim.extraPackages = [
    pkgs.haskell-language-server
    pkgs.hlint
    pkgs.haskellPackages.fourmolu
    pkgs.ghcid
  ];

  vim.extraPlugins = {
    haskell-snippets-nvim.package =
      vp.haskell-snippets-nvim.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
    neotest-haskell.package =
      vp.neotest-haskell.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });
  };

  vim.lazy.plugins = {
    "haskell-tools.nvim" = {
      package = vp.haskell-tools-nvim;
      lazy = false;
    };

    "${vp.ghcid.pname}" = {
      package = vp.ghcid;
      cmd = "Ghcid";
      ft = [ "haskell" ];
      after = ''
        vim.opt.rtp:append("${vp.ghcid}/plugins/nvim")
      '';
    };
  };

  vim.luaConfigRC.haskell = ''
    vim.lsp.config("hls", {
      settings = { haskell = { formattingProvider = "fourmolu" } },
    })
  '';

  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.haskell = [ "fourmolu" ];
  vim.diagnostics.nvim-lint.linters_by_ft.haskell = [ "hlint" ];

  vim.augroups = [{ name = "user_haskell_keymaps"; }];
  vim.autocmds = [{
    event = [ "FileType" ];
    pattern = [ "haskell" ];
    group = "user_haskell_keymaps";
    callback = mkLuaInline ''
      function(ev)
        local opts = { buffer = ev.buf, silent = true }
        vim.keymap.set("n", "<leader>hh", function()
          require("haskell-tools").hoogle.hoogle_signature()
        end, vim.tbl_extend("force", opts, { desc = "Hoogle Signature" }))
        vim.keymap.set("n", "<leader>ea", function()
          require("haskell-tools").lsp.buf_eval_all()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Evaluate code lens" }))
        vim.keymap.set("n", "<leader>rr", function()
          require("haskell-tools").repl.toggle()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Toggle REPL" }))
        vim.keymap.set("n", "<leader>rf", function()
          require("haskell-tools").repl.toggle(vim.api.nvim_buf_get_name(ev.buf))
        end, vim.tbl_extend("force", opts, { desc = "Haskell REPL for file" }))
        vim.keymap.set("n", "<leader>rq", function()
          require("haskell-tools").repl.quit()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Quit REPL" }))
      end
    '';
  }];
}
