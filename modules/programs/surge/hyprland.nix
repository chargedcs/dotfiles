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
        enable = true;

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
                "waybar"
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

            "$mainMod" = "SUPER";

            # BINDINGS
            bind = [
                "$mainMod, RETURN, exec, $terminal"
                "$mainMod, Q, killactive"
                "$mainMod, L, exec, hyprlock"
                "$mainMod, V, exec, firefox"
                "$mainMod SHIFT, V, exec, firefox -P School"
                "$mainMod SHIFT, SPACE, togglefloating"
                "$mainMod, D, exec, $menu"
                "$mainMod, W, exec, rofi -show window"
                "$mainMod SHIFT, D, exec, $menur"
                "$mainMod SHIFT, S, exec, $NIX_CONFIG_HOME/assets/rofi/rofi-gscreenshot.sh"
                "$mainMod SHIFT, Q, exec, $NIX_CONFIG_HOME/assets/rofi/rofi-sleep.sh"
                "$mainMod, F, fullscreen"
                "$mainMod, E, exec, neovide"
                "$mainMod, mouse_down, workspace, e+1"
                "$mainMod, mouse_up, workspace, e-1"

                "$mainMod, 1, workspace, 1"
                "$mainMod, 2, workspace, 2"
                "$mainMod, 3, workspace, 3"
                "$mainMod, 4, workspace, 4"
                "$mainMod, 5, workspace, 5"
                "$mainMod, 6, workspace, 6"
                "$mainMod, 7, workspace, 7"
                "$mainMod, 8, workspace, 8"
                "$mainMod, 9, workspace, 9"

                "$mainMod SHIFT, 1, movetoworkspace, 1"
                "$mainMod SHIFT, 2, movetoworkspace, 2"
                "$mainMod SHIFT, 3, movetoworkspace, 3"
                "$mainMod SHIFT, 4, movetoworkspace, 4"
                "$mainMod SHIFT, 5, movetoworkspace, 5"
                "$mainMod SHIFT, 6, movetoworkspace, 6"
                "$mainMod SHIFT, 7, movetoworkspace, 7"
                "$mainMod SHIFT, 8, movetoworkspace, 8"
                "$mainMod SHIFT, 9, movetoworkspace, 9"

                "$mainMod, 0, workspace, 10"
                "$mainMod SHIFT, 0, movetoworkspace, 10"
            ];

            # WINDOW RESIZING
            bindm = [
                "$mainMod, mouse:272, movewindow"
                "$mainMod, mouse:273, resizewindow"
            ];

            # VOLUME
            bindel = [
                ",XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
                ",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
            ];

            debug = {
                full_cm_proto = true;
            };
        };
    };
}
