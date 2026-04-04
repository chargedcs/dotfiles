{ config, pkgs, nixDotsDirectory, hostname, ... }:

{
    programs.neovide = {
        enable = true;

        settings.font = {
            normal = if hostname == "volt" 
                then [ "JetBrainsMono Nerd Font" ]
            else if hostname == "surge" 
                then [ "Agave Permissive Nerd Font" ] # custom patched font
            else [ "monospace" ]; 

            size = if hostname == "volt" 
                then 12
            else if hostname == "surge" 
                then 14 # custom patched font
            else 12; 
        };
    }; 
}

