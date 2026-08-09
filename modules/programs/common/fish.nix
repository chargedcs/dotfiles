{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.fish = {
        enable = true;
        shellInit = "set fish_greeting\nstarship init fish | source\ncolorscript random";
        shellAliases = {
            colourscript = "colorscript";

            # Emacs
            doom = "~/.emacs.d/bin/doom";
            ecli = "emacs -nw";

            # List
            ls = "lsd -l";
            ll = "lsd -Alh";
            tree = "lsd --tree";

            # Git
            addall = "git add .";
            gitrm  = "git restore --staged";
            commit = "git commit -m";
            push   = "git push";

            # System
            se  = "sudoedit";
            sen = "nvim ${nixDotsDirectory}/hosts/$(hostname)/configuration.nix";
            seh = "nvim ${nixDotsDirectory}/hosts/$(hostname)/home.nix";
            sev = "nvim ${nixDotsDirectory}/programs/nixvim/default.nix";
            nrs = "sudo nixos-rebuild switch --flake ${nixDotsDirectory}#$(hostname) --impure";
            nrb = "sudo nixos-rebuild boot --flake ${nixDotsDirectory}#$(hostname) --impure";
            cn = "cd ${nixDotsDirectory}";
            paru = "cd ${nixDotsDirectory}; sudo nix flake update; sudo nixos-rebuild boot --flake ${nixDotsDirectory}#$(hostname) --impure; cd -";

            # Feeding old habits ;)
            neofetch = "fastfetch";
            ff = "fastfetch";
        };
    };
}

