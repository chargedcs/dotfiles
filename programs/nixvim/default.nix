# lib coming from Nixvim docs
{ config, pkgs, nixDotsDirectory, lib, ... }:
 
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
        ];

        # THEME
        colorschemes.dracula-nvim.enable = true;
        
        # CUSTOM INSTALL FOR DIRED
        extraPlugins = [
            # DIRED
            (pkgs.vimUtils.buildVimPlugin {
                name = "dired";
                src = pkgs.fetchFromGitHub {
                    owner = "X3eRo0";
                    repo = "dired.nvim";
                    # NOTE TO SELF: Please learn how this works.
                    # This is pinning a version I believe, I need to update this.
                    rev = "a6018bf5fd7ce3625153fa116446f6944080d4e5";
                    hash = "sha256-X+GHm5TYiTqGb5fsZUG1cl/rZ580+VOkCYlKufwJNAw=";
                };

                dependencies = [ pkgs.vimPlugins.nui-nvim ];
            })
        ];

        # CONFIG FOR DIRED
        extraConfigLua = ''
            require("dired").setup {
                path_separator = "/",
                show_banner = true,
                show_icons = true,
                show_hidden = true,
                show_dot_dirs = true,
                show_colors = true,
            }
            '';
    };
}
