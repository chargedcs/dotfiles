{ config, pkgs, nixDotsDirectory, ... }:

{
    _module.args.nixDotsDirectory = "${config.home.homeDirectory}/.nixdots";

    imports = [
        ../programs/common/starship.nix
        ../programs/common/fastfetch.nix
        ../programs/common/hyprlock.nix
        ../programs/common/neovide.nix
        ../programs/common/nixvim/default.nix
        (import ../programs/common/fish.nix { inherit config pkgs nixDotsDirectory; }) # Programs that need access to the dotfiles directory will need this.
    ];
}

