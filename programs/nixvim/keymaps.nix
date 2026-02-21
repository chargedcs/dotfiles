{
    keymaps = [
        {
            mode = "n";
            key = "<leader>.";
            action = "<cmd>Dired<CR>"; # dired
        }
        {
            mode = "n";
            key = "<leader>nc";
            action = "<cmd>Dired $HOME/.nixdots/programs/<CR>"; # open dired in config
        }
        {
            mode = "n";
            key = "<leader>bi";
            action = "<cmd>Telescope buffers<CR>"; # replicate Emacs ibuffer
        }
        {
            mode = "n";
            key = "<leader>nt";
            action = "<cmd>Neotree<CR>";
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
            action = "<cmd>botright new | resize 10 | terminal<CR>', opts"; # open a vs-code like terminal below current buffer
        }
    ];

    # leader
    globals.mapleader = " ";
}
