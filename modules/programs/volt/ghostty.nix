{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.ghostty = {
        enable = true;

        settings = {
            theme = "Gruvbox Material Dark"; # built-in theme

            font-size = 13;

            background-opacity = 0.95; # transparent
        };
    };  
}

