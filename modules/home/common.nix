# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, username, hostname, inputs, ... }:

let
    nixDotsDirectory = "${config.home.homeDirectory}/.nixdots"; # define variable for dotfile directory, easy access later
in

    {
    # Defining variables for later use
    home.username = username;
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "25.05"; # do not change, this is the first version I ever used 

    _module.args.nixDotsDirectory = "${config.home.homeDirectory}/.nixdots";

    imports = [ ./${hostname}.nix ../default.nix ];

    xdg.enable = true;

    # Rather than using fish or another shell's config to define environment variables, home manager can handle it.
    home.sessionVariables = {
        EDITOR = "nvim";
        XCURSOR_THEME = "capitaine-cursors-white";
        XCURSOR_SIZE = "24";
        NIX_CONFIG_HOME = "${nixDotsDirectory}";

        # XDG NINJA - tested on surge
        # Bash
        HISTFILE = "$XDG_STATE_HOME/bash/history";
        # Cargo
        CARGO_HOME = "$XDG_DATA_HOME/cargo";
        # NPM
        NPM_CONFIG_INIT_MODULE = "$XDG_CONFIG_HOME/npm/config/npm-init.js";
        NPM_CONFIG_CACHE = "$XDG_CACHE_HOME/npm";
        NPM_CONFIG_TMP="$XDG_RUNTIME_DIR/npm";

        HYPRLAND_DEBUG="full_cm_pronto=true"; # surge
    };

    # fcitx5 is a method of managing keyboards, an alternative to ibus. Allows me to use openbangla (Bangla) keyboard.
    i18n.inputMethod = {
        enable = true;
        type = "fcitx5";

        fcitx5 = {
            addons = with pkgs; [
                fcitx5-gtk
                qt6Packages.fcitx5-configtool
                fcitx5-openbangla-keyboard
                fcitx5-m17n
            ];
            waylandFrontend = true; # use wayland
        };
    };

    # Let Home Manager install and manage itself
    programs.home-manager.enable = true;
}

