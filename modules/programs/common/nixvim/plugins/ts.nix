# TREESITTER AND RELATED PLUGINS HERE
{ pkgs, ... }: # needed as pkgs is used

{
    plugins = {
# treesitter, allows nvim to see code as code and not just text
        treesitter = {
            enable = true;

# basics
            settings = {
                highlight.enable = true;
                indent.enable    = true;
            };

            nixvimInjections = true; # nixvim
                grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars; # support all languages
        };

# autotag for auto html closing, etc.
        ts-autotag = {
            enable = true;

            settings = {
# nice features
                opts = {
                    enable_close = true;
                    enable_rename = true;
                    enable_close_on_slash = false;
                };
            };
        };

# auto-close brackets, quotes, etc.
        nvim-autopairs = {
            enable = true;

# options for it
            settings = {
                check_ts = true;         # using treesitter to help it decide pairing 

# we don't need this in telescope
                    disable_filetype = [ "TelescopePrompt" ];

# quality of life tweaks
                enable_afterquote = true;
                enable_check_bracket_line = true;
                enable_moveright = true;
            };
        };
    };
}

