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
            rev = "46ae687e22192fb806b5977d664ec98af9cf74f6"; # This is the latest commit (23/01/2025) as of 22/02/2026.
            hash = "sha256-cRcO0TDY0v9c/H5vQ1v96WiEkIhJDZkPcw+P58XNL9w=";
        };
    })];

    # Need to hard-configure it, this plugin's pretty niche and not supported by Nixvim
    extraConfigLua = "require('org-bullets').setup()";
}
