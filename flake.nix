{
    description = "A very basic flake";
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        flake-parts.url = "github:hercules-ci/flake-parts";
        systems.url = "github:nix-systems/default-linux";
        home-manager.url = "github:nix-community/home-manager";
        impermanence.url = "github:nix-community/impermanence";
        plasma-manager.url = "github:nix-community/plasma-manager";
        agenix.url = "github:ryantm/agenix";
        nixvim.url = "github:nix-community/nixvim";
        nixpkgs-xr.url = "github:nix-community/nixpkgs-xr";
        obsidian-extensions.url = "github:karaolidis/nix-obsidian-extensions";
        llm-agents.url = "github:numtide/llm-agents.nix/pull/11101/head";

        # make inputs that depend on other inputs use this flake's version
        home-manager.inputs.nixpkgs.follows = "nixpkgs";

        impermanence.inputs.nixpkgs.follows = "nixpkgs";
        impermanence.inputs.home-manager.follows = "home-manager";

        plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
        plasma-manager.inputs.home-manager.follows = "home-manager";

        agenix.inputs.nixpkgs.follows = "nixpkgs";

        nixvim.inputs.nixpkgs.follows = "nixpkgs";
        nixvim.inputs.flake-parts.follows = "flake-parts";
        nixvim.inputs.systems.follows = "systems";

        nixpkgs-xr.inputs.nixpkgs.follows = "nixpkgs";
        nixpkgs-xr.inputs.systems.follows = "systems";

        obsidian-extensions.inputs.nixpkgs.follows = "nixpkgs";

        llm-agents.inputs.nixpkgs.follows = "nixpkgs";
        llm-agents.inputs.systems.follows = "systems";
        llm-agents.inputs.flake-parts.follows = "flake-parts";
    };

    outputs = { self, nixpkgs, flake-parts, systems, ... }@inputs:
        flake-parts.lib.mkFlake { inherit inputs; } {
            systems = import systems;
            perSystem = { config, self', inputs', pkgs, system, ... }: {
                packages = with pkgs; lib.filterAttrs
                    (_: v: lib.isDerivation v)
                    (lib.filesystem.packagesFromDirectoryRecursive {
                        inherit callPackage newScope;
                        directory = ./packages;
                    });
            };
            flake = let
                nixosFor = host: system: nixpkgs.lib.nixosSystem {
                    system = system;
                    specialArgs = { inherit inputs; };
                    modules = [
                        modules/base.nix
                        modules/home-manager.nix
                        modules/state.nix
                        modules/zsh.nix
                        modules/hardware.nix
                        modules/persist.nix
                        modules/agenix.nix
                        modules/nixvim.nix
                        modules/network.nix
                        modules/desktop
                        modules/obsidian.nix
                        modules/ai.nix
                        hosts/${host}
                        {
                            networking.hostName = host;
                            nixpkgs.overlays = [ (final: prev: self.packages.${system}) ];
                        }
                    ];
                };
            in {
                nixosConfigurations = builtins.mapAttrs nixosFor {
                    gurren = "x86_64-linux";
                    lagann = "x86_64-linux";
                    t50 = "x86_64-linux";
                    giga = "x86_64-linux";
                    pipa = "aarch64-linux";
                };
            };
        };
}



