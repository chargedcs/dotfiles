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
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # using unstable as guided originally, may change this in the future for more stability 

    # Setup home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Nixvim
    nixvim = {
      url = "github:nix-community/nixvim";
    };
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.surge = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs;};

      # Use my configuration file and home manager
      modules = [
        ./configuration.nix
        inputs.home-manager.nixosModules.default # home manager is further setup in configuration.nix
      ];
    };
  };
}
