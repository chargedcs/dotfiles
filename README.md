# NixOS Dotfiles
WIP, lots coming here.

> [!IMPORTANT]
> - This config references `/etc/nixos/hardware-configuration.nix`
> - You can change hostname and username. Username is mentioned once in `configuration.nix`, and the hostname is mentioned twice: once in `configuration.nix` and another in `flake.nix`.
> - This repo MUST be cloned somewhere in the home directory.

## Notes:
* `programs/` contains all programs configured in Nix.
* `configs/` contains all regular dotfiles managed by Nix.
* I'm unsure as to how my swap config will work on other systems, I'd recommend you cut that part out or change it.
* Wallpaper from https://github.com/dharmx/walls/tree/main.

## TODO
- Add Hyprland config
- Add Waybar config
