{
    # Some keymaps require some plugins. If you're using my Nixvim config, this shouldn't be an issue.
    keymaps = [
        {
            mode = "n";
            key = "<leader>ff";
            action = "<cmd>botright split | resize 9.5 | Ex<CR>"; # NetRW, trying to replicate Dired 
        }
        {
            mode = "n";
            key = "<leader>nc";
            action = "<cmd>botright split | resize 9.5 | Ex $HOME/.nixdots/modules/programs/common/nixvim<CR>"; # open NetRW in config
        }
        # requires snacks.nvim
        # runs lua code
        {
            mode = "n";
            key = "<leader>.";
            action = "<cmd>:lua Snacks.dashboard.pick('oldfiles')<CR>"; # runs lua that lets runs a dashboard function to see recent files
        }
        # requires neo-tree.nvim
        {
            mode = "n";
            key = "<leader>nt";
            action = "<cmd>Neotree toggle<CR>"; # toggle neotree
        }
        {
            mode = "n";
            key = "<leader>sr";
            action = "<cmd>vsplit<CR>"; # split right
        }
        {
            mode = "n";
            key = "<leader>sb";
            action = "<cmd>split<CR>"; # split below
        }
        {
            mode = "n";
            key = "<leader>ot";
            action = "<cmd>belowright new | resize 12.5 | terminal<CR>"; # open a vs-code like terminal below current buffer
        }
        {
            mode = "n";
            key = "<leader>hrr";
            action = "<cmd>belowright new | resize 12.5 | terminal sudo nixos-rebuild switch --flake $NIX_CONFIG_HOME\\#$(hostname) --impure<CR>"; # from doom to reload NixOS
        }
        {
            mode = "n";
            key = "<leader>bk";
            action = "<cmd>bdelete<CR>"; # kill buffer - similar to emacs
        }
        {
            mode = "n";
            key = "<leader>ml";
            action = "<cmd>e $HOME/.extra/nvim.org<CR>"; # Edit main file
        }
        {
            mode = "n";
            key = "<leader>mla";
            action = "<cmd>e $HOME/.extra/nvim.org_archive<CR>"; # View org archive
        }

        # BROWSER STYLE
        # Ctrl W to force close tabs
        # Ctrl T to create buffer
        # Ctrl Tab & Shift tab to cycle through them
        {
            mode = "n";
            key = "<C-w>";
            action = "<cmd>bdelete!<CR>"; # force kill buffer - similar to a browser
            options.nowait = true; # NOTE: there are built-in neovim keychords that start with <C-w>. This option makes closing tabs instant, but gives no chance to use these cords. You will have to manually map them.
        }
        {
            mode = "n";
            key = "<C-t>";
            action = "<cmd>enew<CR>"; # create buffer - similar to a browser
        }
        {
            mode = "n";
            key = "<C-Tab>";
            action = "<cmd>bnext<CR>"; # move forward through buffers
        }
        {
            mode = "n";
            key = "<C-S-Tab>";
            action = "<cmd>bprevious<CR>"; # move backward through buffers
        }
    ];

    # leader
    globals.mapleader = " ";
}
