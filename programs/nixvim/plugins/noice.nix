{
    # new ui tweaks, inspired by LazyVim: https://www.lazyvim.org/plugins/ui
    plugins.noice = {
        enable = true;

        settings = {
            routes = [
                {
                    # filtering which messages are sent to the bottom right of my screen
                    filter = {
                        event = "msg_show";
                        # small unimportant messages
                        any = [
                            { find = "%d+L, %d+B"; }
                            { find = "; after #%d+"; }
                            { find = "; before #%d+"; }
                        ];
                    };
                    view = "mini";
                }
            ];

            notify.enabled = false;

            presets = { 
                # makes search normal
                bottom_search = true;
                # makes commands go on top instead of the middle
                command_palette = true;
                # explains itself
                long_message_to_split = true;
            };
        };
    };
}
