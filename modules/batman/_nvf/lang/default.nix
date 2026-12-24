# Explicit imports for language-owned configuration.
{ ... }:
{
  imports = [
    ./dprint.nix
    ./elm.nix
    ./gleam.nix
    ./haskell.nix
    ./lua.nix
    ./markdown.nix
    ./nix.nix
    ./ocaml.nix
    ./purescript.nix
    ./python.nix
    ./rescript.nix
    ./simple.nix
    ./typescript.nix
    ./web.nix
    ./yaml.nix
  ];
}
