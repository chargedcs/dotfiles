# lib coming from Nixvim docs
{ config, pkgs, nixDotsDirectory, lib, ... }:

# TODO
# - snacks.nvim dashboard
# - fix noice moving modeline to the bottom
# - organise

{
    programs.nixvim = {
        enable = true;

        # Quality of life
        viAlias = true; # symlinks vi binary to nvim
        vimAlias = true; # symlinks vim binary to nvim
        waylandSupport = true; # not sure which improvements this bring, but as a Wayland user I thought this could help

        # SETTINGS
        opts = {
            # line numbers
            number = true;
            relativenumber = true; # lines around the number you are on are relative
            cursorline = true; # line you're on is highlighted

            tabstop     = 4;    # looks like
            shiftwidth  = 4;    # actually is
            softtabstop = 4;     
            expandtab   = true;  
            smarttab    = true;  
        };

        opts.list = true;
        opts.listchars = {
            tab = "→ ";        
            trail = "·";
            nbsp = "␣";
        };

        # KEYBINDS
        globals.mapleader = " ";

        keymaps = [
            {
                mode = "n";
                key = "<leader>.";
                action = "<cmd>Dired<CR>"; # dired
            }
            {
                mode = "n";
                key = "<leader>nc";
                action = "<cmd>Dired $HOME/.nixdots/programs/<CR>"; # open dired in config
            }
            {
                mode = "n";
                key = "<leader>bi";
                action = "<cmd>Telescope buffers<CR>"; # replicate Emacs ibuffer
            }
            {
                mode = "n";
                key = "<leader>nt";
                action = "<cmd>Neotree<CR>";
            }
            {
                mode = "n";
                key = "<leader>sr";
                action = "<cmd>vsplit<CR>"; # split right
            }
            {
                mode = "n";
                key = "<leader>sb";
                action = "<cmd>split<CR>"; # split below
            }
        ];

        # THEME, PLUGINS
        colorschemes.dracula-nvim.enable = true;
        plugins = {
            lualine.enable = true;
            cord.enable = true;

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
                };
            };

            # CODE COMPLETION
            cmp = {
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

            # ICONS FOR CODE COMPLETION
            lspkind = {
                enable = true;

                settings.mode = "symbol_text";

                cmp = {
                    enable = true;
                    maxwidth = 50;
                    ellipsis_char = "...";
                };
            };

            telescope = {
                enable = true;

                extensions = {
                    fzf-native = {
                        enable = true;
                        fuzzy = true;
                        caseMode = "smart_case";
                    };
                };

                keymaps = {
                    "<leader>ff" = {
                        action = "find_files";
                        options = {
                            desc = "Telescope find files";
                        };
                    };
                    "<leader>fg" = {
                        action = "live_grep";
                        options = {
                            desc = "Telescope live grep";
                        };
                    };
                    "<leader>fb" = {
                        action = "buffers";
                        options = {
                            desc = "Telescope buffers";
                        };
                    };
                    "<leader>fh" = {
                        action = "help_tags";
                        options = {
                            desc = "Telescope help tags";
                        };
                    };
                };
            };

            # treesitter, allows nvim to see code as code and not just text
            treesitter = {
                enable = true;

                # basics
                settings = {
                    highlight.enable = true;
                    indent.enable    = true;
                };

                nixvimInjections = true; # nixvim
                grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars; # support all languages
            };


            # autotag for auto html closing, etc.
            ts-autotag = {
                enable = true;

                settings = {
                    # nice features
                    opts = {
                        enable_close = true;
                        enable_rename = true;
                        enable_close_on_slash = false;
                    };
                };
            };

            # auto-close brackets, quotes, etc.
            nvim-autopairs = {
                enable = true;

                # options for it
                settings = {
                    check_ts = true;         # using treesitter to help it decide pairing 

                    # we don't need this in telescope
                    disable_filetype = [ "TelescopePrompt" ];
        
                    # quality of life tweaks
                    enable_afterquote = true;
                    enable_check_bracket_line = true;
                    enable_moveright = true;
                };
            };

            # new ui tweaks, inspired by LazyVim: https://www.lazyvim.org/plugins/ui
            noice = {
                enable = true;

                settings = {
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
        }; 

        # DASHBOARD, can't find a way to configure in Nix yet.
        extraPlugins = [
            # DASHBOARD
            pkgs.vimPlugins.dashboard-nvim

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

        # CONFIG FOR DASHBOARD, DIRED
        extraConfigLua = ''
            require('dashboard').setup {
                -- config
                theme = 'hyper',
                config = {
                    header = {
                        ' ███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗',
                        ' ████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║',
                        ' ██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║',
                        ' ██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║',
                        ' ██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║',
                        ' ╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝',
                    },
                    packages = { enable = true }, -- show how many plugins neovim loaded
                    -- limit how many projects list, action when you press key or enter it will run this action.
                    -- action can be a function type, e.g.
                    -- action = func(path) vim.cmd('Telescope find_files cwd=' .. path) end
                    project = { enable = true, limit = 8, label = "", action = 'Telescope find_files cwd=' },
                    mru = { enable = true, limit = 10, label = "", cwd_only = false },
                    footer = {}, -- footer
                },
            }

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

