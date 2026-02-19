{
    # CODE COMPLETION
    plugins.cmp = {
        enable = true;

        autoEnableSources = true; # communication with language servers

        settings = {
            sources = [ # where to get autocompletion from?
                { name = "nvim_lsp"; } # functions, variables, etc.
                { name = "buffer"; } # in the current file
                { name = "path"; } # paths in my system
            ];

            # actually being able to use the suggestions
            mapping = {
                "<CR>"      = "cmp.mapping.confirm({ select = true })";

                # TAB AND SHIFT TAB TO GO THROUGH SUGGESTIONS
                "<Tab>" = ''
                                cmp.mapping(function(fallback)
                                        if cmp.visible() then
                                        cmp.select_next_item()
                                        else
                                        fallback()
                                        end
                                        end, { "i", "s" })
                '';

                "<S-Tab>" = ''
                                cmp.mapping(function(fallback)
                                        if cmp.visible() then
                                        cmp.select_prev_item()
                                        else
                                        fallback()
                                        end
                                        end, { "i", "s" })
                '';
            };
        };
    };

}
