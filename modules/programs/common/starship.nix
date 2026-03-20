{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.starship = {
        enable = true;
        settings = {
            julia = {
                format = "[$symbol$version]($style) ";
                symbol = "ஃ ";
                style = "bold green";
            };

            memory_usage = {
                format = "$symbol[\${ram}( | \${swap})]($style) ";
                threshold = 70;
                style = "bold dimmed white";
                disabled = false;
            };

            package = {
                disabled = false;
            };

            python = {
                format = "[$symbol$version]($style) ";
                style = "bold green";
            };

            rust = {
                format = "[$symbol$version]($style) ";
                style = "bold green";
            };

            line_break = {
                disabled = true;
            };

            scan_timeout = 100;
        };
    }; 
}

