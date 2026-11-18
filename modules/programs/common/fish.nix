{ hostname, nixDotsDirectory, ... }:

{
    programs.fish = {
        enable = true;
        interactiveShellInit = "set -g fish_greeting\ncolorscript random";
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
            sen = "nvim ${nixDotsDirectory}/modules/system/${hostname}.nix";
            seh = "nvim ${nixDotsDirectory}/modules/home/${hostname}.nix";
            sev = "nvim ${nixDotsDirectory}/modules/programs/common/nixvim/default.nix";
            nrs = "sudo nixos-rebuild switch --flake ${nixDotsDirectory}#${hostname} --impure";
            nrb = "sudo nixos-rebuild boot --flake ${nixDotsDirectory}#${hostname} --impure";
            cn = "cd ${nixDotsDirectory}";
            paru = "bash ${nixDotsDirectory}/scripts/update-minecraft.sh; nix flake update --flake ${nixDotsDirectory}; and sudo nixos-rebuild boot --flake ${nixDotsDirectory}#${hostname} --impure";

            # Feeding old habits ;)
            neofetch = "fastfetch";
            ff = "fastfetch";
        };
    };
}

