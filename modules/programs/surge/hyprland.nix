# CONFIG MAY HAVE ISSUES, ONCE AGAIN I HAVE HAD GROK CONVERT IT TO NIX, AND I AM DEBUGGING FROM THERE.
{
config,
pkgs,
nixDotsDirectory,
username,
...
}:

{
    wayland.windowManager.hyprland = {
        enable = false;

        configType = "hyprlang";

        settings = {
            # MONITOR SETUP
            monitor = "DP-1,1920x1080@144,0x0,1";

            # VARIABLES
            "$terminal" = "alacritty";
            "$fileManager" = "thunar";
            "$menu" = "rofi -show drun";
            "$menur" = "rofi -show run";

            # ENVIRONMENT VARIABLES
            env = [
                "XCURSOR_THEME,capitaine-cursors-white"
                "XCURSOR_SIZE,24"
                "HYPRCURSOR_THEME,capitaine-cursors-white"
                "HYPRCURSOR_SIZE,24"
            ];

            # AUTOSTART
            exec-once = [
                # "waybar"
                "swaybg -i ${nixDotsDirectory}/assets/wallpapers/surge.jpg"
                "nm-applet"
                "openrgb --profile \"Duncan\""
                "fcitx5"
                "blueman-applet"
                "fusermount -u ~/.extra" # clear any old mounts
                "rclone mount jolt:/home/${username}/.extra/ ~/.extra/ --vfs-cache-mode writes --daemon" # mount
            ];

            # MISC
            general = {
                # GAPS
                gaps_in = 5;
                gaps_out = 10;
                # COLOURS
                border_size = 2;
                "col.active_border" = "rgba(c4a7e7ee)";
                "col.inactive_border" = "rgba(595959aa)";
                resize_on_border = false;
                allow_tearing = false;
                layout = "scrolling"; # hyprscrolling
            };

            # coming soon to hyprland, just not in the version packaged yet
            # sets width when in scrolling mode
            #windowrule = {
                #name = "firefox_starting_width";
                #"match:class" = "firefox";
                #scrolling_width = 1.0;
                #};

            # NICE EXTRAS
            decoration = {
                rounding = 8;
                active_opacity = 1.0;
                inactive_opacity = 1.0;
                shadow = {
                    enabled = true;
                    range = 4;
                    render_power = 3;
                    color = "rgba(1a1a1aee)";
                };
                blur = {
                    enabled = true;
                    size = 3;
                    passes = 1;
                    vibrancy = 0.1696;
                };
            };

            # ANIMATIONS
            animations = {
                enabled = "yes";
                bezier = [
                    "easeOutQuint,0.23,1,0.32,1"
                    "easeInOutCubic,0.65,0.05,0.36,1"
                    "linear,0,0,1,1"
                    "almostLinear,0.5,0.5,0.75,1.0"
                    "quick,0.15,0,0.1,1"
                ];
                animation = [
                    "global, 1, 10, default"
                    "border, 1, 5.39, easeOutQuint"
                    "windows, 1, 4.79, easeOutQuint"
                    "windowsIn, 1, 4.1, easeOutQuint, popin 87%"
                    "windowsOut, 1, 1.49, linear, popin 87%"
                    "fadeIn, 1, 1.73, almostLinear"
                    "fadeOut, 1, 1.46, almostLinear"
                    "fade, 1, 3.03, quick"
                    "layers, 1, 3.81, easeOutQuint"
                    "layersIn, 1, 4, easeOutQuint, fade"
                    "layersOut, 1, 1.5, linear, fade"
                    "fadeLayersIn, 1, 1.79, almostLinear"
                    "fadeLayersOut, 1, 1.39, almostLinear"
                    "workspaces, 1, 1.94, almostLinear, fade"
                    "workspacesIn, 1, 1.21, almostLinear, fade"
                    "workspacesOut, 1, 1.94, almostLinear, fade"
                ];
            };

            # plugin for scrolling layout
            plugin.hyprscrolling = {
                column_width = 0.5;
                fullscreen_on_one_column = false;
            };

            # LAYOUT
            dwindle = {
                pseudotile = true;
                preserve_split = true;
            };

            master = {
                new_status = "master";
            };

            # DISABLING STUFF
            misc = {
                force_default_wallpaper = 0;
                disable_hyprland_logo = true;
            };

            # INPUT, I DON'T HAVE A TOUCHPAD
            input = {
                kb_layout = "us";
                follow_mouse = 1;
                sensitivity = 0;
                touchpad = {
                    natural_scroll = false;
                };
            };


            device = {
                name = "epic-mouse-v1";
                sensitivity = -0.5;
            };

            "$mainmod" = "super";

            # bindings
            bind = [
                "$mainmod, return, exec, $terminal"
                "$mainmod, q, killactive"
                "$mainmod, l, exec, hyprlock"
                "$mainmod, v, exec, firefox"
                "$mainmod shift, v, exec, firefox -P School"
                "$mainmod shift, space, togglefloating"
                "$mainmod, d, exec, $menu"
                "$mainmod, w, exec, rofi -show window"
                "$mainmod shift, d, exec, $menur"
                "$mainmod shift, s, exec, ${nixDotsDirectory}/assets/rofi/rofi-gscreenshot.sh"
                "$mainmod shift, q, exec, ${nixDotsDirectory}/assets/rofi/rofi-sleep.sh"
                "$mainmod, t, exec, ${nixDotsDirectory}/assets/rofi/rofi-wr.sh"
                "$mainmod, f, fullscreen"
                "$mainmod, e, exec, neovide"
                "$mainmod, mouse_down, workspace, e+1"
                "$mainmod, mouse_up, workspace, e-1"

                "$mainmod, 1, workspace, 1"
                "$mainmod, 2, workspace, 2"
                "$mainmod, 3, workspace, 3"
                "$mainmod, 4, workspace, 4"
                "$mainmod, 5, workspace, 5"
                "$mainmod, 6, workspace, 6"
                "$mainmod, 7, workspace, 7"
                "$mainmod, 8, workspace, 8"
                "$mainmod, 9, workspace, 9"

                "$mainmod shift, 1, movetoworkspace, 1"
                "$mainmod shift, 2, movetoworkspace, 2"
                "$mainmod shift, 3, movetoworkspace, 3"
                "$mainmod shift, 4, movetoworkspace, 4"
                "$mainmod shift, 5, movetoworkspace, 5"
                "$mainmod shift, 6, movetoworkspace, 6"
                "$mainmod shift, 7, movetoworkspace, 7"
                "$mainmod shift, 8, movetoworkspace, 8"
                "$mainmod shift, 9, movetoworkspace, 9"

                "$mainmod, 0, workspace, 10"
                "$mainmod shift, 0, movetoworkspace, 10"
            ];

            # window resizing
            bindm = [
                "$mainmod, mouse:272, movewindow"
                "$mainmod, mouse:273, resizewindow"
            ];

            # volume
            bindel = [
                ",XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+"
                ",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"
                ",XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
            ];

            debug = {
                full_cm_proto = true;
            };
        };
    };
}
