# since pkgs are used for extraPlugins
{ pkgs, ... }:

{
    # In the future I may switch to Neorg as a more Neovim-oriented implementation of org mode's features.
    # I'm using this plugin for the moment, as it supports Emacs org files, which I can sync with mobile.
    plugins.orgmode = {
        enable = true;

        settings = {
            org_agenda_files = "~/.extra/*"; # folder for org agenda files
            org_default_notes_file = "~/.extra/nvim.org"; # for shortcuts
            org_startup_folded = "showeverything"; # don't fold things
        };
    };

    # Bullets (not packaged)
    extraPlugins = [(pkgs.vimUtils.buildVimPlugin {
        name = "org-bullets";
        src = pkgs.fetchFromGitHub {
            owner = "akinsho";
            repo = "org-bullets.nvim";
            rev = "503fe053550879cc202086a40454e46a87c41ddb"; # This is the latest commit (24/03/2026) as of 23/04/2026
            hash = "sha256-Tgeqr/Zd1hJXXaln4XWGS5aZqypnpfNxgO/+pQVk7jg=";
        };
    })];

    # Need to hard-configure it, this plugin's pretty niche and not supported by Nixvim
    extraConfigLua = "require('org-bullets').setup()";
}
