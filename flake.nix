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
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        nixvim.url = "github:nix-community/nixvim";
        cysinfo.url = "git+https://codeberg.org/charged/cysinfo.git"; # my own!!
    };

    outputs = { self, nixpkgs, ... }@inputs:
        let
            system = "x86_64-linux";
            username = "sougato";
            mkHost = hostname: nixpkgs.lib.nixosSystem {
                inherit system;

                specialArgs = { inherit inputs username hostname; };

                modules = [
                    /etc/nixos/hardware-configuration.nix # hardcoded, but this file is usually here anyway
                    ./hosts/${hostname}.nix
                    ./modules/system/common.nix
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



