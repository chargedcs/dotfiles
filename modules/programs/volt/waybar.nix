{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.waybar = {
        enable = true;
        settings = {
            mainBar = {
                height = 36;
                spacing = 4;

                modules-left = [
                    "custom/logo"
                    "custom/divider"
                    "sway/workspaces"
                    "custom/divider"
                    "sway/window"
                ];

                modules-center = [ ];

                modules-right = [
                    "tray"
                    "custom/divider"
                    "cpu"
                    "custom/divider"
                    "memory"
                    "custom/divider"
                    "pulseaudio"
                    "custom/divider"
                    "backlight"
                    "custom/divider"
                    "battery"
                    "custom/divider"
                    "clock"
                ];

                # "hyprland/workspaces" = {
                #     disable-scroll = true;
                #     all-outputs = true;
                #     warp-on-scroll = false;
                #     format = "{icon}";
                #     format-icons = {
                # 	"1" = "";
                # 	"2" = "";
                # 	"3" = "";
                # 	"4" = "";
                # 	"5" = "";
                #     };
                # };

                "custom/logo" = {
                    format = "  ";
                };

                idle_inhibitor = {
                    format = "{icon}";
                    format-icons = {
                        activated = "";
                        deactivated = "";
                    };
                };

                tray = {
                    spacing = 10;
                };

                clock = {
                    tooltip-format = "<big>{:%A, %B %d}</big>\n<tt><small>{calendar}</small></tt>";
                    format = "{:%d/%m/%y %H:%M}";
                };

                cpu = {
                    format = " {usage}%";
                    tooltip = false;
                };

                memory = {
                    format = " {used}/{total}";
                };

                pulseaudio = {
                    format = "{icon} {volume}%";
                    format-bluetooth = "{icon} {volume}%";
                    format-muted = "";
                    format-icons = {
                        headphone = "";
                        default = ["" ""];
                    };
                    scroll-step = 1; # by how much does the volume change when scrolling
                    on-click = "pavucontrol";
                };

                backlight = {
                    device = "intel_backlight";
                    format = "{icon} {percent}%";
                    format-icons = ["" ""];
                };

                battery = {
                    format = "{icon} {capacity}%";
                    interval = 60;
                    format-icons = {
                        default = ["󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹"];
                        charging = ["󰢟" "󰢜" "󰂆" "󰂇" "󰂈" "󰢝" "󰂉" "󰢞" "󰂊" "󰂋" "󰂅"];
                    };
                    weighted-average = true;
                };

                "custom/divider" = {
                    format = "|";
                };

                "custom/invisdivider" = {
                    format = " ";
                };

                "sway/window" = {
                    format = "{title}";
                    max-length = 50;
                    rewrite = {
                        "(.*) ~" = "Alacritty";
                        "~" = "Alacritty";
                    };
                };
            };
        };
        style = ''
            * {
        border: none;
            border-radius: 0;
            min-height: 0;
            font-family: Iosevka Nerd Font;
            font-size: 16px;
            font-weight: bold;
              }

            window#waybar {
            background-color: #1d1d1d;
        color: #d84e4a;
           transition-property: background-color;
           transition-duration: 0.5s;
            }

            window#waybar.hidden {
        opacity: 0.5;
            }

        #workspaces {
        background-color: transparent;
       color: #d84e4a;
        }

      #workspaces button {
    all: initial;
    min-width: 0;
    box-shadow: inset 0 -3px transparent;
    padding: 2px 4px;
    margin: 4px 3px;
    border-radius: 0px;
    color: #d84e4a; 
    }

        #workspaces button:hover {
        box-shadow: inherit;
        text-shadow: inherit;
      }

        #workspaces button.urgent {
        background-color: #d77777;
        }

      #workspaces button:active {
        color: #ffffff;
        }

        #workspaces button.focused {
        color: #d77777;
        }


        #tray {
        border-radius: 4px;
        margin: 4px 3px;
        padding: 2px 2px;
        }

        #clock {
        padding-right: 10px
        }

        #custom-divider {
        font-family: Ubuntu Mono;
        color: #282c34;
           font-size: 16px;
           /* font-weight: bold; */
        }

        #cpu {
            color: #d77777;
        }

        #pulseaudio {
            color: #d77777;
        }

        #battery {
            color: #d77777;
        }

        '';
    };
}

