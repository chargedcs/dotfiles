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
        # urls
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # Nixpkgs
        nixvim.url = "github:nix-community/nixvim"; # Neovim 
        cysinfo.url = "git+https://codeberg.org/charged/cysinfo.git"; # my own!!
        niri.url = "github:sodiboo/niri-flake"; # Niri
        spicetify-nix.url = "github:Gerg-L/spicetify-nix"; # Spotify modding

        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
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

                    inputs.home-manager.nixosModules.default # home manager
                ];
            };
        in {
            nixosConfigurations = {
                surge = mkHost "surge";
                volt = mkHost "volt";
            };
        };
}



