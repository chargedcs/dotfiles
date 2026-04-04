# lib coming from Nixvim docs
{ config, pkgs, nixDotsDirectory, lib, hostname, ... }:

{
    programs.nixvim = {
        enable = true;

        imports = [
            ./keymaps.nix
            ./options.nix
            ./plugins/telescope.nix
            ./plugins/lsp.nix
            ./plugins/cmp.nix
            ./plugins/ts.nix
            ./plugins/noice.nix
            ./plugins/snacks.nix
            ./plugins/misc.nix
            ./plugins/orgmode.nix
        ];

        # THEME BASED ON HOSTNAME
        # colorschemes.gruvbox-material.enable = hostname == "volt";
        # colorschemes.tokyonight.enable = hostname == "surge";

        colorschemes.gruvbox-material.enable = true;

        # PULL FROM GITHUB
        # extraPlugins = [];

        # CUSTOM LUA
        # extraConfigLua = '' '';
    };
}
