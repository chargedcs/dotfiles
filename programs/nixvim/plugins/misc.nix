# misc, not big enough for its own file

{
    plugins = {
        lualine.enable = true; # modeline
        cord.enable = true; # Discord RPC

        # tabs
        bufferline = {
            enable = true;

            settings.options.always_show_bufferline = false; # tabs won't show if I'm only editing a single file
        };

        # dependencies for packages I can't remember
        web-devicons.enable = true;
    }; 

}
