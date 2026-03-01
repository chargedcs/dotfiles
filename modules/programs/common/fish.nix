{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.fish = {
        enable = true;
        shellInit = "set fish_greeting\nstarship init fish | source";
        shellAliases = {
            colourscript = "colorscript";

            # Emacs
            doom = "~/.emacs.d/bin/doom";
            ecli = "emacs -nw";

            # List
            ls = "lsd -l";
            ll = "lsd -Alh";

            # Git
            addall = "git add .";
            gitrm  = "git restore --staged";
            commit = "git commit -m";
            push   = "git push";

            # Dotfiles
            d   = "git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME";
            dls = "d ls-tree --full-tree -r --name-only HEAD";
            da  = "d add -u";
            dc  = "d commit -m";
            dp  = "d push";
            ds  = "d status";
            drm = "d restore --staged";

      # System
      se  = "sudoedit";
      sen = "nvim ${nixDotsDirectory}/hosts/$(hostname)/configuration.nix";
      seh = "nvim ${nixDotsDirectory}/hosts/$(hostname)/home.nix";
      sev = "nvim ${nixDotsDirectory}/programs/nixvim/default.nix";
      nrs = "sudo nixos-rebuild switch --flake ${nixDotsDirectory}#$(hostname) --impure";
      nrb = "sudo nixos-rebuild boot --flake ${nixDotsDirectory}#$(hostname) --impure";
      cn = "cd ${nixDotsDirectory}";

      # Feeding old habits ;)
      neofetch = "fastfetch";
      ff = "fastfetch";
    };
  };
}

