# NixOS Dotfiles
WIP, lots coming here.

This branch will become the main one soon.

> [!IMPORTANT]
> - This config references `/etc/nixos/hardware-configuration.nix`
> - You can change hostname and username. Username is mentioned once in `configuration.nix`, and the hostname is mentioned twice: once in `configuration.nix` and another in `flake.nix`.

## Hardcoded Areas
* The config is hardcoded so this repo be cloned somewhere in the home directory.
* The username is defined once in `flake.nix`, however it is set up in a way that only one user can have a configuration. I don't use multi-user setups as of yet, so this works for me. 

## Common & Hosts
This config is setup with 2 types of config files:
* Anything in `common` folders/files will be settings for all hosts.
* Anything in `surge` for example, contain host specific configs. In this case, my desktop is `surge`.

## Notes:
* `modules/programs/` contains all programs configured in Nix. This also includes `modules/programs/common/nixvim/`: my Nixvim (Neovim) configuration.
* `assets/` contains all regular dotfiles managed by Nix.
* I'm unsure as to how my swap config will work on other systems, I'd recommend you cut that part out or change it.
* Wallpaper from https://github.com/dharmx/walls/tree/main.

## Configs not in Nix
* Emacs
* Hyprland
