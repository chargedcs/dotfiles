# misc, not big enough for its own file

{
    plugins = {
        # modeline
        lualine = {
            enable = true;

            # use one modeline that changes based on the window you're in: useful if many windows are open, which usually would also create a lot of modelines
            settings.options.globalstatus = true;
        };

        # tabs
        bufferline = {
            enable = true;

            settings.options.always_show_bufferline = false; # tabs won't show if I'm only editing a single file
        };

        # side file manager
        neo-tree = {
            enable = true;

            settings.filesystem.hijack_netrw_behavior = "disabled";
        };

        # one-liners
        cord.enable = true; # Discord RPC
        colorizer.enable = true; # Hex Codes
        which-key.enable = true; # from Emacs
        web-devicons.enable = true; # dependencies for packages I can't remember
        wakatime.enable = true; # coding time :)
    }; 

}
