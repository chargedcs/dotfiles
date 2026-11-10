{
    description = "NixOS config flake";

    inputs = {
        # urls
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # Nixpkgs
        nixvim.url = "github:nix-community/nixvim"; # Neovim 
        cysinfo.url = "git+https://codeberg.org/charged/cysinfo.git"; # my own!!
        niri.url = "github:sodiboo/niri-flake"; # Niri

        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # secure boot
        lanzaboote = {
            url = "github:nix-community/lanzaboote/v1.2.0";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # artcaraft
        nix-craftapps = {
            url = "github:olafkfreund/nix-craftapps";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { self, nixpkgs, ... }@inputs:
        let
            system = "x86_64-linux";
            username = "sou";
            mkHost = hostname: nixpkgs.lib.nixosSystem {
                inherit system;

                specialArgs = { inherit inputs username hostname; };

                modules = [
                    (if builtins.pathExists ./hosts/hardware/${hostname}.nix
                     then ./hosts/hardware/${hostname}.nix
                     else /etc/nixos/hardware-configuration.nix) # Local fallback until hardware is captured.
                    ./hosts/${hostname}.nix
                    ./modules/system/common.nix

                    inputs.home-manager.nixosModules.default # home manager
                    inputs.lanzaboote.nixosModules.lanzaboote # lanzaboote
                    inputs.nix-craftapps.nixosModules.default # artcraft
                ];
            };
        in {
            formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;

            nixosConfigurations = {
                surge = mkHost "surge";
                volt = mkHost "volt";
            };
        };
}



