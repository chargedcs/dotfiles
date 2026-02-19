{
    # Quality of life
    viAlias = true; # symlinks vi binary to nvim
    vimAlias = true; # symlinks vim binary to nvim
    waylandSupport = true; # not sure which improvements this bring, but as a Wayland user I thought this could help

    # SETTINGS
    opts = {
        # line numbers
        number = true;
        relativenumber = true; # lines around the number you are on are relative
        cursorline = true; # line you're on is highlighted

        tabstop     = 4;    # looks like
        shiftwidth  = 4;    # actually is
        softtabstop = 4;     
        expandtab   = true;  
        smarttab    = true;  
    };

    # nice indicators of spacing
    opts.list = true;
    opts.listchars = {
        tab = "→ ";        
        trail = "·";
        nbsp = "␣";
    };
}
