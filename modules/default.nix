{ config, pkgs, nixDotsDirectory, hostname, ... }:

{
    _module.args.nixDotsDirectory = "${config.home.homeDirectory}/.nixdots"; # making a module thing variable idk

    imports = [
        ./programs/common/starship.nix
        ./programs/common/fastfetch.nix
        ./programs/common/hyprlock.nix
        ./programs/common/neovide.nix
        ./programs/common/nixvim/default.nix
        (import ./programs/common/fish.nix { inherit config pkgs nixDotsDirectory; }) # Programs that need access to the dotfiles directory will need this.
        ./programs/${hostname}/alacritty.nix
        ./programs/${hostname}/waybar.nix
        ./programs/${hostname}/rofi.nix
        ./programs/${hostname}/dunst.nix
        ./programs/${hostname}/ghostty.nix
    ];
}

