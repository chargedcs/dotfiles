# "inputs" taking in the Nixvim input from flake.nix
{ config, pkgs, username, hostname, inputs, ... }:

{
    imports = [
        # Only thing volt has that surge doesn't.
        ../programs/${hostname}/sway.nix
    ];

    gtk = {
        enable = true;
        theme = {
            package = pkgs.orchis-theme;
            name = "Orchis-Red-Dark";
        };
        gtk4.theme = config.gtk.theme;
        iconTheme = {
            package = pkgs.tela-icon-theme;
            name = "Tela-red-dark";
        };
        font.name = "Iosevka Nerd Font";
    };
}

