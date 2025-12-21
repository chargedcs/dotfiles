{ config, pkgs, nixDotsDirectory, ... }:

{
  programs.waybar = {
	  enable = true;
	  settings = {
	    mainBar = {
		    height = 36;
		    spacing = 4;

		    modules-left = [
		      "hyprland/workspaces"
			    "custom/divider"
			    "hyprland/window"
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
		      format = "{used}/{total}";
		    };

		    pulseaudio = {
		      format = "{volume}%";
		      on-click = "pavucontrol";
		    };

		    "custom/divider" = {
		      format = "|";
		    };

		    "custom/invisdivider" = {
		      format = " ";
		    };

		    "hyprland/window" = {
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
		    font-family: Ubuntu Nerd Font Propo Light;
		    font-size: 14px;
		    font-weight: bold;
			  }

		    window#waybar {
			background-color: #12121c;
	    color: #a2abe6;
		   transition-property: background-color;
		   transition-duration: 0.5s;
		    }

		    window#waybar.hidden {
	    opacity: 0.5;
		    }

	    #workspaces {
		background-color: transparent;
       color: #a2abe6;
	    }

      #workspaces button {
    all: initial;
    min-width: 0;
    box-shadow: inset 0 -3px transparent;
    padding: 2px 4px;
    margin: 4px 3px;
    border-radius: 0px;
    color: #a2abe6; 
    }

	    #workspaces button:hover {
		box-shadow: inherit;
		text-shadow: inherit;
      }

	    #workspaces button.urgent {
		background-color: #f38ba8;
	    }

      #workspaces button.active {
    color: #c4caf5;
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

'';
  };
}

