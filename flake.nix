###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
# ------------------------------------------- #
# This configuration is originally based off  #
# Vimjoyer on YouTube. 	                      #
###############################################

{
    description = "NixOS config flake";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        # FEISHIN IS CURRENTLY BROKEN ON THE LATEST VERSION, I AM PINNING IT.
        nixpkgs-feishin.url = "github:nixos/nixpkgs/fe416aaedd397cacb33a610b33d60ff2b431b127";
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        nixvim.url = "github:nix-community/nixvim";
    };

    outputs = { self, nixpkgs, ... }@inputs:
        let
            system = "x86_64-linux";
            username = "sougato";
            mkHost = hostname: nixpkgs.lib.nixosSystem {
                inherit system;

                specialArgs = { inherit inputs username hostname; };

                modules = [
                    ./hosts/${hostname}/configuration.nix
                    inputs.home-manager.nixosModules.default
                ];
            };
        in {
            nixosConfigurations = {
                surge = mkHost "surge";
                volt = mkHost "volt";
            };
        };
}



