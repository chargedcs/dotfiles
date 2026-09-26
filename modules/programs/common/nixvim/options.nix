{
    # Quality of life
    viAlias = true; # symlinks vi binary to nvim
    vimAlias = true; # symlinks vim binary to nvim
    waylandSupport = true; # not sure which improvements this bring, but as a Wayland user I thought this could help

    # SETTINGS
    opts = {
        # guifont = "JetBrainsMono Nerd Font:h12"; # also set in neovide config (neovide.nix)

        # line numbers
        number = true;
        relativenumber = true; # lines around the number you are on are relative
        cursorline = true; # line you're on is highlighted

        tabstop     = 4;    # looks like
        shiftwidth  = 4;    # actually is
        softtabstop = 4;     
        expandtab   = true;  
        smarttab    = true;  

        # nice indicators of spacing
        list = true;
        listchars = {
            tab = "→ ";        
            trail = "·";
            nbsp = "␣";
        };
    };

    # netrw settings
    globals = {
        netrw_banner       = 0;
        netrw_liststyle    = 3;
        netrw_altv         = 1;
        netrw_browse_split = 4; # opens file in last buffer, then closes it 
    };

    # when I have NetRW open (since I want it behaving like Emacs Dired), esc will kill it
    autoCmd = [
        {
            event = "FileType";
            pattern = "netrw";
            command = "nnoremap <buffer> <Esc> :bdelete<CR>";
        }
    ];
}
