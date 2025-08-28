{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.waybar = {
	enable = true;
	settings = {
	    mainBar = {
		height = 32;
		spacing = 4;

		modules-left = [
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
			"clock"
		];

		"sway/workspaces" = {
		    disable-scroll = true;
		    all-outputs = true;
		    warp-on-scroll = false;
		    format = "{icon}";
		    format-icons = {
			"1" = "";
			"2" = "";
			"3" = "";
			"4" = "";
			"5" = "";
			"6" = "󰲪";
			"7" = "󰲬";
			"8" = "󰲮";
			"9" = "󰲰";
		    };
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
		    format = "{:%d/%m/%y - %H:%M}";
		};

		cpu = {
		    format = "CPU {usage}%";
		    tooltip = false;
		};

		memory = {
		    format = "Mem {used}G/{total}G";
		};

		pulseaudio = {
		    format = "Vol {volume}%";
		    on-click = "pavucontrol";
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
			"(.*) — Zen Browser" = "Zen";
			"Zen Browser" = "Zen";
			"(.*) Emacs" = "Doom";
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
		    font-family: JetBrains Mono Nerd Font;
		    font-size: 13px;
		    font-weight: bold;
			}

		    window#waybar {
			background-color: #0d0d0d;
	    color: #c5c8c6;
		   transition-property: background-color;
		   transition-duration: 0.5s;
		    }

		    window#waybar.hidden {
	    opacity: 0.5;
		    }

	    #workspaces {
		background-color: transparent;
	    }

	    #workspaces button {
	    all: initial;
		 /* Remove GTK theme values (waybar #1351) */
		 min-width: 0;
		 /* Fix weird spacing in materia (waybar #450) */
		 box-shadow: inset 0 -3px transparent;
		 /* Use box-shadow instead of border so the text isn't offset */
	    padding: 2px 8px;
	    margin: 4px 3px;
		    border-radius: 0px;
	    }

	    #workspaces button:hover {
		box-shadow: inherit;
		text-shadow: inherit;
	    }

	    #workspaces button.urgent {
		background-color: #f38ba8;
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
		   font-size: 14px;
		   /* font-weight: bold; */
	    }

	    tooltip {
		border-radius: 8px;
	    padding: 15px;
		     background-color: #131822;
	    }

	    tooltip label {
	    padding: 5px;
		     background-color: #131822;
	    }
'';
};
}

