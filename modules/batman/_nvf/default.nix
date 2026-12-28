# Entry point and ownership map for the NVF configuration.
{ ... }:
{
  imports = [
    ./core.nix
    ./options.nix
    ./mappings.nix
    ./autocmds.nix
    ./editor/default.nix
    ./ui/default.nix
    ./git.nix
    ./modules/canola.nix
    ./modules/diagnostics.nix
    ./modules/fff.nix
    ./modules/formatting.nix
    ./modules/hover.nix
    ./modules/inc-rename.nix
    ./modules/leetcode.nix
    ./modules/lsp-actions.nix
    ./modules/markview.nix
    ./modules/mcphub.nix
    ./modules/neotest.nix
    ./modules/overseer.nix
    ./modules/package-info.nix
    ./modules/trouble.nix
    ./modules/ts-error-translator.nix
    ./modules/which-key.nix
    ./lsp.nix
    ./better-diagnostic-virtual-text.nix
    ./sidekick.nix
    ./lang/default.nix
    ./packages.nix
  ];
}
