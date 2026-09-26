# CONVERTED, THEN MODIFIED FROM MY OLD SWAY CONFIG
# The way I'm doing this is having my config be converted to Nix by AI and then I debug from there :)

{ config, pkgs, nixDotsDirectory, lib, username, ... }:

let
    # NIX NEEDS VARIABLES BEFORE
    mod = "Mod4";

    left   = "h";
    down   = "j";
    up     = "k";
    right  = "l";

    # Default programs (nixified)
    term = "${pkgs.alacritty}/bin/alacritty";
    menu = "${pkgs.rofi}/bin/rofi -show drun";
in
    {
    wayland.windowManager.sway = {
        enable = false; # using Niri atm
        package = pkgs.swayfx; # SwayFX

        wrapperFeatures.gtk = true; # idk if I need this

        checkConfig = false; # SwayFX too, it stops errors as Nix doesn't know SwayFX additions exist when checking the config.

        # SwayFX extras
        extraConfig = ''
                    shadows enable
                    corner_radius 5
        '';

        config = {
            modifier = mod;
            terminal = term;

            floating.modifier = mod;

            # Border, and disabling titles
            window = {
                border = 2;
                titlebar = false;
            };

            # gaps
            gaps.inner = 7;
            gaps.outer = 0;

            # COLOURS
            colors = {
                focused = {
                    border = "#d84e4a";
                    background = "#d84e4a";
                    text = "#d84e4a";
                    indicator = "d84e4a";
                    childBorder = "d84e4a";
                };

                #focused_inactive = {
                #    border = "#3c3836";
                #    background = "#3c3836";
                #    text = "#3c3836";
                #    indicator = "#3c3836";
                #    childBorder = "#3c3836";
                #};
                unfocused = {
                    border = "#1d1d1d";
                    background = "#1d1d1d";
                    text = "#1d1d1d";
                    indicator = "#1d1d1d";
                    childBorder = "#1d1d1d";
                };
                urgent = {
                    border = "#2f343a";
                    background = "#900000";
                    text = "#c678dd";
                    indicator = "#900000";
                    childBorder = "#900000";
                };
                placeholder = {
                    border = "#000000";
                    background = "#0c0c0c";
                    text = "#c678dd";
                    indicator = "#000000";
                    childBorder = "#0c0c0c";
                };
                background = "#a9a1e1";
            };

            # Natural scrolling, with 2 fingers
            input = {
                "type:touchpad" = {
                    natural_scroll = "enabled";
                    # tap = "enabled";
                    scroll_method = "two_finger";
                };
                # FOR TRACKPOINT
                "type:pointer" = {
                    accel_profile = "flat";
                    pointer_accel = "0.27";
                };
            };

            # Wallpaper, display & laptop scaling
            output = {
                "*" = {
                    bg = "${nixDotsDirectory}/assets/wallpapers/volt.jpg stretch";
                };
                "eDP-1" = {
                    mode = "1920x1080@60Hz";
                    scale = "1.25";
                };
            };

            # Cursor theme
            seat = {
                "seat0" = {
                    xcursor_theme = "capitaine-cursors-white";
                    # xcursor_size = "24";
                };
            };

            bars = []; # default bar being removed

            keybindings = lib.mkOptionDefault {
                "${mod}+Return"      = "exec ${term}";
                "${mod}+q"           = "kill";
                "${mod}+Shift+s"     = "exec ${nixDotsDirectory}/assets/rofi/rofi-gscreenshot.sh";
                "${mod}+Shift+q"     = "exec ${nixDotsDirectory}/assets/rofi/rofi-sleep.sh";
                "${mod}+d"           = "exec ${menu}";
                "${mod}+Shift+d"     = "exec ${pkgs.rofi}/bin/rofi -show run";
                "${mod}+w"           = "exec ${pkgs.rofi}/bin/rofi -show window";

                # FOR TRACKPOINT"${mod}+Shift+r"     = "reload";
                "${mod}+e"           = "exec neovide";
                "${mod}+v"           = "exec ${pkgs.firefox}/bin/firefox";
                "${mod}+Shift+v"     = "exec ${pkgs.firefox}/bin/firefox -P school";
                "${mod}+l"           = "exec hyprlock";

                "${mod}+${left}"     = "focus left";
                "${mod}+${down}"     = "focus down";
                "${mod}+${up}"       = "focus up";
                # "${mod}+${right}"    = "focus right";
                "${mod}+Left"        = "focus left";
                "${mod}+Down"        = "focus down";
                "${mod}+Up"          = "focus up";
                "${mod}+Right"       = "focus right";

                "${mod}+Shift+${left}"   = "move left";
                "${mod}+Shift+${down}"   = "move down";
                "${mod}+Shift+${up}"     = "move up";
                "${mod}+Shift+${right}"  = "move right";
                "${mod}+Shift+Left"      = "move left";
                "${mod}+Shift+Down"      = "move down";
                "${mod}+Shift+Up"        = "move up";
                "${mod}+Shift+Right"     = "move right";

                "${mod}+1"           = "workspace number 1";
                "${mod}+2"           = "workspace number 2";
                "${mod}+3"           = "workspace number 3";
                "${mod}+4"           = "workspace number 4";
                "${mod}+5"           = "workspace number 5";
                "${mod}+6"           = "workspace number 6";
                "${mod}+7"           = "workspace number 7";
                "${mod}+8"           = "workspace number 8";
                "${mod}+9"           = "workspace number 9";
                "${mod}+0"           = "workspace number 10";

                "${mod}+Shift+1"     = "move container to workspace number 1";
                "${mod}+Shift+2"     = "move container to workspace number 2";
                "${mod}+Shift+3"     = "move container to workspace number 3";
                "${mod}+Shift+4"     = "move container to workspace number 4";
                "${mod}+Shift+5"     = "move container to workspace number 5";
                "${mod}+Shift+6"     = "move container to workspace number 6";
                "${mod}+Shift+7"     = "move container to workspace number 7";
                "${mod}+Shift+8"     = "move container to workspace number 8";
                "${mod}+Shift+9"     = "move container to workspace number 9";
                "${mod}+Shift+0"     = "move container to workspace number 10";

                "${mod}+b"           = "splith";
                "${mod}+s"           = "layout stacking";
                "${mod}+Shift+w"     = "layout tabbed";
                "${mod}+f"           = "fullscreen";
                "${mod}+Shift+space" = "floating toggle";
                "${mod}+space"       = "focus mode_toggle";
                "${mod}+a"           = "focus parent";

                "${mod}+Shift+minus" = "move scratchpad";
                "${mod}+minus"       = "scratchpad show";

                "${mod}+r"           = "mode resize";

                # Volume
                "XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +5%";
                "XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -5%";
                "XF86AudioMute"        = "exec pactl set-sink-mute   @DEFAULT_SINK@ toggle";

                # Brightness (needs brightnessctl)
                "XF86MonBrightnessUp"   = "exec brightnessctl set +5%";
                "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
            };

            # Startup
            startup = [
                { command = "${pkgs.waybar}/bin/waybar"; }
                { command = "${pkgs.networkmanagerapplet}/bin/nm-applet"; }
                { command = "${pkgs.fcitx5}/bin/fcitx5"; }
                { command = "${pkgs.fuse}/bin/fusermount -u -z ~/.extra || true"; }
                { command = "${pkgs.rclone}/bin/rclone mount jolt:/home/${username}/.extra/ ~/.extra/ --config ~/.config/rclone/rclone.conf --vfs-cache-mode writes --daemon"; }
                { command = "${pkgs.autotiling}/bin/autotiling"; }
            ];
        };  
    };
}
