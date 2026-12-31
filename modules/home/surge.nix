# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, username, hostname, inputs, ... }:

{
    imports = [
        ../programs/${hostname}/hyprland.nix
        ../programs/${hostname}/hyprlock.nix
    ];

    gtk = {
        enable = true;
        colorScheme = "dark";
        theme = {
            package = pkgs.catppuccin-gtk.override {
                variant = "mocha";
                accents = [ "lavender" ];
            };
            name = "catppuccin-mocha-lavender-standard";
        };
        gtk2.theme = null;
        gtk4.theme = config.gtk.theme;
        iconTheme = {
            package = pkgs.tela-icon-theme;
            name = "Tela-purple-dark";
        };
        font.name = "Ubuntu Sans";
    };

    dconf.settings."org/gnome/desktop/interface".accent-color = "purple";

    qt = {
        enable = true;
        style.name = "kvantum";
        kvantum = {
            enable = true;
            settings.General.theme = "catppuccin-mocha-lavender";
            themes = [
                (pkgs.catppuccin-kvantum.override {
                    variant = "mocha";
                    accent = "lavender";
                })
            ];
        };
    };
}

