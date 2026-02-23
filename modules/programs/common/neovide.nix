{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.neovide = {
        enable = true;

        settings.font = {
            normal = [ "JetBrainsMono Nerd Font" ]; # ensure installed
            size = 12.0;
        };
    }; 
}

