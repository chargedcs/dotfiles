###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, usernameGiven, inputs, ... }:

let
    nixDotsDirectory = "${config.home.homeDirectory}/.nixdots"; # define variable for dotfile directory, easy access later
in

    {
    # Defining variables for later use
    home.username = "${usernameGiven}";
    home.homeDirectory = "/home/${config.home.username}";
    home.stateVersion = "25.05"; # I'm pretty sure I'm not supposed to change this, but not sure 

    home.packages = with pkgs; [
        # These packages are needed for language servers on neovim:
        # NOTE: I have since switched to Nixvim, these may no longer be required and automatically handled by it.
        python3
        python311Packages.pip
        nodejs
        rustc
        cargo
        ripgrep

        # Packages needed for Emacs' vterm
        gnumake
        libtool
    ];

    # xdg.configFile & mkOutOfStoreSymlink allow me to link files that I haven't converted to Nix. It also allows me to edit my configs and have them live update.
    # FOR THE FUTURE, NOTE TO SELF: Try not to hardcode .config/hypr/hyprland.conf for example. I should just specify hyprland instead and have XDG handle the rest. Not sure how to do that for now.
    # IMPORTANT: The config auto syncs from dotfiles --> config location and NOT the other way around.
    xdg.configFile = {
        "${config.home.homeDirectory}/.config/hypr/hyprland.conf" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/configs/hypr/hyprland.conf";
            recursive = true;
        };
        "${config.home.homeDirectory}/Pictures/mwall.jpg" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/configs/mwall.jpg"; # wallpaper
            recursive = true;
        };
        "${config.home.homeDirectory}/.config/emacs/config.org" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/configs/emacs/config.org";
            recursive = true;
        };
        "${config.home.homeDirectory}/.config/emacs/init.el" = {
            source = config.lib.file.mkOutOfStoreSymlink "${nixDotsDirectory}/configs/emacs/init.el";
            recursive = true;
        };
    };

    # All config files that are configured in Nix.
    # NOTE TO SELF: these relative links only work when Nix knows all these files have been added to the repo. Until a new file has been git added to the repo, it won't be recognized.
    imports = [
        ./programs/starship.nix
        (import ./programs/fish.nix { inherit config pkgs nixDotsDirectory; }) # Programs that need access to the dotfiles directory will need this.
        ./programs/fastfetch.nix
        ./programs/dunst.nix
        ./programs/rofi.nix
        ./programs/alacritty.nix
        ./programs/waybar.nix
        ./programs/hyprlock.nix
        ./programs/hyprpanel.nix
        ./programs/neovide.nix

        # NIXVIM
        inputs.nixvim.homeModules.nixvim
        ./programs/nixvim/default.nix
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

        # XDG NINJA
        # Bash
        HISTFILE = "$XDG_STATE_HOME/bash/history";
        # Cargo
        CARGO_HOME = "$XDG_DATA_HOME/cargo";
        # NPM
        NPM_CONFIG_INIT_MODULE = "$XDG_CONFIG_HOME/npm/config/npm-init.js";
        NPM_CONFIG_CACHE = "$XDG_CACHE_HOME/npm";
        NPM_CONFIG_TMP="$XDG_RUNTIME_DIR/npm";

        HYPRLAND_DEBUG="full_cm_pronto=true";
    };

    # GTK theme, cursor and font set all from Nix :)
    gtk = {
        enable = true;
        theme = {
            package = pkgs.orchis-theme;
            name = "Orchis-Purple-Dark";
        };
        iconTheme = {
            package = pkgs.tela-icon-theme;
            name = "Tela-purple-dark";
        };
        font.name = "Ubuntu Sans";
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
