# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, username, hostname, inputs, ... }:

{
    imports = [
        ../programs/${hostname}/hyprland.nix
        ../programs/${hostname}/niri.nix # needs the niri-flake added
    ];

    gtk = {
        enable = true;
        #theme = {
        #    package = pkgs.orchis-theme;
        #    name = "Orchis-Purple-Dark";
        #};
        gtk4.theme = config.gtk.theme;
        iconTheme = {
            package = pkgs.tela-icon-theme;
            name = "Tela-purple-dark";
        };
        font.name = "Ubuntu Sans";
    };
}

