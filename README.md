# NixOS Dotfiles
Version française [ici](./README.fr-CA.md).

This repository contains my personal dotfiles. As it is written declaratively in Nix, it should work on most systems with minimal modification!

![Volt Scrot](./assets/screenshots/volt_01-03-2026.png)
Above: My ThinkPad desktop setup with SwayFX, Waybar & Nixvim.

> [!IMPORTANT]
> - This config references `/etc/nixos/hardware-configuration.nix`
> - You can change hostname and username. Both are mentioned once in `flake.nix`.
> - As of February 2026, my Dotfiles are now setup for multiple hosts meaning you will need to understand how to modify the configuration to match yours, while picking one of my configs to use.
> - This repo is expected to be cloned in the home directory. I personally use `~/.nixdots/`.
> - This configuration contains an autostart command with `rclone` that mounts my server's directories to `/home/${username}/.extra/`. You will likely need to remove this part.

## Using my Dotfiles
NixOS makes this easy! Simply clone the repository:
```bash
# Cloning the repo into a nice folder
git clone https://codeberg.org/charged/Dotfiles.git ~/.nixdots

# Delete any links to my repo
rm -rf ~/.nixdots/.git

# Build
sudo nixos-rebuild boot --flake ~/.nixdots#$(hostname) --impure
```
Make sure to reboot your system after, then enjoy! Make sure you have made any specifc changes your system needs.

## Common & Hosts
This config is setup with 2 types of config files:
* Anything in `common` folders/files will be settings for all hosts.
* Anything in `surge` for example, contain host specific configs. In this case, my desktop is `surge`.

## Notes:
* `modules/programs/` contains all programs configured in Nix. This also includes `modules/programs/common/nixvim/`: my Nixvim (Neovim) configuration.
* `assets/` contains non-nix files, such as wallpapers, scripts or screenshots.
* Wallpapers from [dharmx/walls](https://github.com/dharmx/walls/).
* I now use the Dank Material Shell instead of Waybar on `surge`. Because of this autostart references to it have been removed and you may not have a bar when logging into that configuration. Please grab DMS or manually enable my Waybar configuration.

## Legacy Configurations
Before using NixOS (2025 & earlier), I managed configurations using the Git bare method. Those configurations are located [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

# Unlicense
Full text can be found in the [UNLICENSE](./UNLICENSE) file.

This is free and unencumbered software released into the public domain.<br>
For more information, please refer to <https://unlicense.org/>
