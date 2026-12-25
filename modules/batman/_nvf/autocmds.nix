# Shared editor autocmds previously loaded from dotfiles.
{ lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  vim.augroups = [
    { name = "user/file-post"; clear = true; }
    { name = "user/linting"; clear = true; }
    { name = "user/quickfix"; clear = true; }
    { name = "user/codecompanion"; clear = true; }
  ];

  vim.autocmds = [
    {
      event = [ "UIEnter" "BufReadPost" "BufNewFile" ];
      group = "user/file-post";
      callback = mkLuaInline ''
        function(args)
          local file = vim.api.nvim_buf_get_name(args.buf)
          local buftype = vim.api.nvim_get_option_value("buftype", { buf = args.buf })

          if not vim.g.ui_entered and args.event == "UIEnter" then
            vim.g.ui_entered = true
          end

          if file ~= "" and buftype ~= "nofile" and vim.g.ui_entered then
            vim.api.nvim_exec_autocmds("User", { pattern = "FilePost", modeline = false })
            pcall(vim.api.nvim_del_augroup_by_name, "user/file-post")

            vim.schedule(function()
              vim.api.nvim_exec_autocmds("FileType", {})
              if vim.g.editorconfig then
                require("editorconfig").config(args.buf)
              end
            end)
          end
        end
      '';
    }
    {
      event = [ "BufWritePost" "InsertLeave" "BufEnter" ];
      group = "user/linting";
      callback = mkLuaInline ''
        function()
          require("lint").try_lint()
        end
      '';
    }
    {
      event = [ "QuickFixCmdPost" ];
      group = "user/quickfix";
      callback = mkLuaInline ''
        function()
          vim.cmd("Trouble qflist open")
        end
      '';
    }
    {
      event = [ "User" ];
      pattern = [ "CodeCompanionInlineFinished" ];
      group = "user/codecompanion";
      callback = mkLuaInline ''
        function(request)
          require("conform").format({ bufnr = request.buf })
        end
      '';
    }
  ];

  vim.luaConfigRC.treesitter-range-guard = ''
    -- Guard against nil/invalid nodes in the Neovim 0.12 Treesitter range path.
    local original_get_range = vim.treesitter.get_range
    vim.treesitter.get_range = function(node, source, metadata)
      if not node or not node.range then
        return { 0, 0, 0, 0, 0, 0 }
      end
      return original_get_range(node, source, metadata)
    end
  '';
}
