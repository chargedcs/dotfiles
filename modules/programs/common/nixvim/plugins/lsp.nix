{
    plugins = {
# Lsp improvements
        lsp-lines.enable = true;
        lsp-format.enable = true;

# lsp
        lsp = {
            enable = true;
            inlayHints = true;
# Specify languages
            servers = {
                html.enable = true;
                lua_ls.enable = true;
                pyright.enable = true;
                jsonls.enable = true;
                nixd.enable = true;
                clangd.enable = true;
            };
        };

# ICONS FOR CODE COMPLETION
        lspkind = {
            enable = true;

            settings = {
                mode = "symbol_text";
                enable = true;
                max_width = 50;
                ellipsis_char = "...";
            };
        };
    };
}
