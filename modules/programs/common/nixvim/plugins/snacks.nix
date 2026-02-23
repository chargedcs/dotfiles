{
    # extras in one plugin
    plugins.snacks = {
        enable = true;

        settings = {
            # smooth scroll
            scroll.enabled = true;
            # visually showing indent lines
            indent.enabled = true;
            notifier.enabled = true;

            # dashboard
            dashboard = {
                sections = [
                    {
                        header = ''
                                ███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗
                                ████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║
                                ██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║
                                ██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║
                                ██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║
                                ╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝
                        '';
                    }
                    {
                        section = "keys";
                    }
                ];
            };
        };
    };
}
