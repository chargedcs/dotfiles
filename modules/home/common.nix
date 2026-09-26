# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, username, hostname, inputs, ... }:

let
    nixDotsDirectory = "${config.home.homeDirectory}/.nixdots"; # define variable for dotfile directory, easy access later
in

    {
    # Defining variables for later use
    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "25.05"; # do not change, this is the first version I ever used 

    #home.packages = with pkgs; [
    #   
    #];

    _module.args.nixDotsDirectory = "${config.home.homeDirectory}/.nixdots"; # making a module thing variable idk

    # NOTE TO SELF: these relative links only work when Nix knows all these files have been added to the repo. Until a new file has been git added to the repo, it won't be recognized.
    imports = [
        ./${hostname}.nix # depending on what the user is using

        # Main programs
        ../programs/common/starship.nix
        ../programs/common/fastfetch.nix
        ../programs/common/hyprlock.nix
        ../programs/common/neovide.nix
        ../programs/common/nixvim/default.nix
        (import ../programs/common/fish.nix { inherit config pkgs nixDotsDirectory; }) # Programs that need access to the dotfiles directory will need this.
        ../programs/${hostname}/alacritty.nix
        ../programs/${hostname}/waybar.nix
        ../programs/${hostname}/rofi.nix
        ../programs/${hostname}/ghostty.nix
        ../programs/${hostname}/niri.nix # relies on the flake

        # Nixvim 
        inputs.nixvim.homeModules.nixvim
    ];

    # Rather than using fish or another shell's config to define environment variables, home manager can handle it.
    home.sessionVariables = {
        EDITOR = "nvim";
        XDG_DATA_HOME = "${config.home.homeDirectory}/.local/share";
        XDG_CONFIG_HOME = "${config.home.homeDirectory}/.config";
        XDG_STATE_HOME = "${config.home.homeDirectory}/.local/state";
        XDG_CACHE_HOME = "${config.home.homeDirectory}/.cache";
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

