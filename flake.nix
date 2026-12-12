{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-intel-mac.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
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
    ryan-nvim = {
      url = "github:ryanbas21/dotfiles";
      flake = false;
    };
    nvf = {
      url = "github:NotAShelf/nvf/v26.07";
      inputs.nixpkgs.follows = "nixpkgs";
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

    # Default deployment model-routing policy, independently editable here.
    model-router = {
      url = "github:ryanbas21/nixos-configuration/feat/agents-riglets-integration?dir=config/model-router";
      flake = false;
    };

    # Track the integration branch until the riglets PR is merged.
    riglets = {
      url = "github:ryanbas21/riglets/142129bc08e64e3bceee9969025af091ea25ed8b";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.llm-agents.follows = "llm-agents";
      inputs.rigup.follows = "rigup";
      inputs.personal-dotfiles.follows = "ryan-nvim";
      inputs.model-router.follows = "model-router";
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
