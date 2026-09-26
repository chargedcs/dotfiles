{
    plugins.telescope = {
        enable = true;

        settings.defaults = {
            # replicating ivy mode, thanks to this comment: https://github.com/nvim-telescope/telescope.nvim/issues/848#issuecomment-1437928837 
            layout_strategy = "bottom_pane";
            layout_config.height = 0.235;
            border = false;
            sorting_strategy = "ascending";
        };

        extensions = {
            fzf-native = {
                enable = true;
                # fuzzy = true;
                # caseMode = "smart_case";
            };
        };

        keymaps = {
            "<leader>f." = {
                action = "find_files";
                options = {
                    desc = "Telescope find files";
                };
            };
            "<leader>fg" = {
                action = "live_grep";
                options = {
                    desc = "Telescope live grep";
                };
            };
            "<leader>fb" = {
                action = "buffers";
                options = {
                    desc = "Telescope buffers";
                };
            };
            "<leader>fh" = {
                action = "help_tags";
                options = {
                    desc = "Telescope help tags";
                };
            };
            "<leader>bi" = {
                action = "buffers";
                options = {
                    desc = "Telescope list buffers";
                };
            };
        };
    };
}
