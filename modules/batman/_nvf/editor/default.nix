# Explicit imports for core editing workflows.
{ ... }:
{
  imports = [
    ./autopairs.nix
    ./completion.nix
    ./snacks.nix
    ./folds.nix
    ./snippets.nix
    ./terminal.nix
    ./treesitter-endwise.nix
  ];
}
