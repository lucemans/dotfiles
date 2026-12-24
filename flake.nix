{
  inputs = {
    audiocpp-src = {
      url = "github:0xShug0/audio.cpp/eeeca9e88b42509707486efb37bb5edb3b1ca48e";
      flake = false;
    };
    zonos3-src = {
      url = "github:Zyphra/ZONOS3-Mini/bcb66617512e4d09082438ade8be764af3213327";
      flake = false;
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    prisma-nixpkgs.url = "github:NixOS/nixpkgs/5ed627539ac84809c78b2dd6d26a5cebeb5ae269";
    nixpkgs-litellm.url = "github:NixOS/nixpkgs/9efb001ca77459072832ddf26b31e36ea7c6fe46";
    nixpkgs-llama-swap.url = "github:NixOS/nixpkgs/39b5f66b5e5b20ccd09f8bb68dfb44126068fe94";
    nixpkgs-discord.url = "github:NixOS/nixpkgs/nixos-unstable";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    preservation.url = "github:nix-community/preservation";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";
    wrappers.url = "github:Lassulus/wrappers";
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";
    activate-linux.url = "github:Kaisia-Estrel/activate-linux";
    activate-linux.inputs.nixpkgs.follows = "nixpkgs";
    ethereum-nix.url = "github:nix-community/ethereum.nix";
    ethereum-nix.inputs.nixpkgs.follows = "nixpkgs";
    lanzaboote.url = "github:nix-community/lanzaboote";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs";
    launchpi.url = "github:v3xlabs/launchpi";
    launchpi.inputs.nixpkgs.follows = "nixpkgs";
    omp.url = "github:can1357/oh-my-pi";
    omp.inputs.nixpkgs.follows = "nixpkgs";
    herdr.url = "github:herdrdev/herdr";
    herdr.inputs.nixpkgs.follows = "nixpkgs";
    koi.url = "github:v3xlabs/koi";
    koi.inputs.nixpkgs.follows = "nixpkgs";
    plan-env-md.url = "github:v3xlabs/plan-env-md";
    plan-env-md.inputs.nixpkgs.follows = "nixpkgs";
    eth-data.url = "github:v3xlabs/eth-data";
    eth-data.inputs.nixpkgs.follows = "nixpkgs";
    auto-commit.url = "github:v3xlabs/auto-commit";
    auto-commit.inputs.nixpkgs.follows = "nixpkgs";
    gitgui.url = "github:v3xlabs/gg";
    gitgui.inputs.nixpkgs.follows = "nixpkgs";
    tablet.url = "github:v3xlabs/tablet";
    tablet.inputs.nixpkgs.follows = "nixpkgs";
    midjournal.url = "github:lucemans/midjournal";
    midjournal.inputs.nixpkgs.follows = "nixpkgs";
    missiond.url = "github:v3xlabs/missiond";
    missiond.inputs.nixpkgs.follows = "nixpkgs";
    voice-channel.url = "github:v3xlabs/voice-channel";
    voice-channel.inputs.nixpkgs.follows = "nixpkgs";
    metered-usage.url = "github:v3xlabs/metered-usage";

    attic.url = "github:zhaofengli/attic";
    deploy-rs.url = "github:serokell/deploy-rs";
    deploy-rs.inputs.nixpkgs.follows = "nixpkgs";
    voxtype.url = "github:peteonrails/voxtype";

    temple.url = "github:v3xlabs/temple";
    temple.inputs.nixpkgs.follows = "nixpkgs";

    # `--override-input dotfiles-private path:./nix/private-stub`
    dotfiles-private.url = "git+ssh://git@100.127.0.11:2222/lucemans/dotfiles-private.git";

    # `--override-input inference-data path:./nix/private-stub`, which has no voices
    inference-data = {
      url = "git+ssh://git@100.127.0.11:2222/lucemans/inference-data.git?lfs=1";
      flake = false;
    };

    kettle-forge.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/kettle-forge.git";
    kettle-code.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/kettle-code.git";
    kettle-butler.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/kettle-butler.git?ref=refs/tags/v0.1.32";
    kettle-ledger.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/kettle-ledger.git";
    ingestarr.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/ingestarr.git";
    ingestarr.inputs.nixpkgs.follows = "nixpkgs";
    duplex.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/duplex.git?ref=refs/tags/v0.0.10";
    duplex.inputs.nixpkgs.follows = "nixpkgs";
    dmn.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/dmn.git?ref=master";
    playground.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/playground.git";
    secret-sauce.url = "git+ssh://git@100.127.0.11:2222/v3xlabs/secret-sauce.git";
    secret-sauce.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux" "aarch64-linux"];

      imports = [
        inputs.home-manager.flakeModules.home-manager
        inputs.treefmt-nix.flakeModule
        ./nix/treefmt.nix
        ./nix/devshell.nix
        ./hosts
        ./modules
      ];
    };
}
