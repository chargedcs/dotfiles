{ config, pkgs, nixDotsDirectory, hostname, ... }:

{
    programs.neovide = {
        enable = true;

        settings.font = {
            normal = [ "JetBrainsMono Nerd Font" ];
            size = 12;
        };
    }; 
}

