{ config, pkgs, nixDotsDirectory, hostname, ... }:

{
    programs.neovide = {
        enable = false;

        settings.font = {
            normal = [ "JetBrainsMono Nerd Font" ];
            size = 12;
        };
    }; 
}

