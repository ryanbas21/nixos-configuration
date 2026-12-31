{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mermaid-rs-renderer.url = "github:1jehuang/mermaid-rs-renderer";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:NotAShelf/nvf/v26.07";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    meow-yarn = {
      url = "github:meowshed/meow.yarn.nvim/fa4ae754ef74cfef42f8cb01fbe0859341810113";
      flake = false;
    };
    ghost-nvim = {
      url = "github:mrwatts88/ghost.nvim/e077f2db1144da85f896c6562415913e89534aa4";
      flake = false;
    };
    fzf-git-sh = {
      url = "github:junegunn/fzf-git.sh";
      flake = false;
    };
    summer-day-and-night = {
      url = "github:MathisP75/summer-day-and-night";
      flake = false;
    };
    psysonic.url = "github:Psysonic/psysonic";
    llm-agents.url = "github:numtide/llm-agents.nix";
    rigup = {
      url = "github:YPares/rigup.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.llm-agents.follows = "llm-agents";
    };

    # Pin the merged Riglets release, not the pre-merge PR head.
    riglets = {
      url = "github:ryanbas21/riglets/0c23e84b5a343e7656b0d0da230d26560c485a75";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.llm-agents.follows = "llm-agents";
      inputs.rigup.follows = "rigup";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree = {
      url = "github:vic/import-tree";
      flake = false;
    };
    vicinae.url = "github:vicinaehq/vicinae";
  };

  outputs = inputs: import ./outputs.nix inputs;
}
