{ config, nixDotsDirectory, ... }:

{
    imports = [
        ../programs/surge/alacritty.nix
        ../programs/surge/dunst.nix
        ../programs/surge/rofi.nix
        ../programs/surge/waybar.nix
        ../programs/surge/hyprpanel.nix
    ];

    # xdg.configFile & mkOutOfStoreSymlink allow me to link files that I haven't converted to Nix. It also allows me to edit my configs and have them live update.
    # FOR THE FUTURE, NOTE TO SELF: Try not to hardcode .config/hypr/hyprland.conf for example. I should just specify hyprland instead and have XDG handle the rest. Not sure how to do that for now.
    # IMPORTANT: The config auto syncs from dotfiles --> config location and NOT the other way around.
    xdg.configFile = {
        "${config.home.homeDirectory}/.config/hypr/hyprland.conf" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/assets/hypr/hyprland.conf";
            recursive = true;
        };
        "${config.home.homeDirectory}/Pictures/mwall.jpg" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/assets/mwall.jpg"; # wallpaper
            recursive = true;
        };
        "${config.home.homeDirectory}/.config/emacs/config.org" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/assets/emacs/config.org";
            recursive = true;
        };
        "${config.home.homeDirectory}/.config/emacs/init.el" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/assets/emacs/init.el";
            recursive = true;
        };
    };
}

