{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.hyprpanel = {
	enable = false;
	settings = {
	    bar.customModules = {
		storage.paths = [ "/" ];
		microphone.label = true;
		netstat.label = true;
		cpu.label = true;
		worldclock.formatDiffDate = "%a %b %d  %I:%M %p %Z";
		worldclock.showIcon = true;
	    };

	    wallpaper = {
		enable = false;
		image = "$HOME/Pictures/mwall.jpg";
		pywal = false;
	    };

	    bar.battery.label = true;
	    bar.bluetooth.label = false;
	    bar.clock.format = "%H:%M";
	    bar.layouts = {
		"0" = {
		    left = [ "dashboard" "windowtitle" "media" ];
		    middle = [ "workspaces" ];
		    right = [ "systray" "volume" "clock" "notifications" ];
		};
		"1" = {
		    left = [ "dashboard" "workspaces" "windowtitle" ];
		    middle = [ "media" ];
		    right = [ "volume" "clock" "notifications" ];
		};
		"2" = {
		    left = [ "dashboard" "workspaces" "windowtitle" ];
		    middle = [ "media" ];
		    right = [ "volume" "clock" "notifications" ];
		};
	    };

	    menus.dashboard.shortcuts.enabled = false;
	    menus.dashboard.stats.enabled = false;
	    menus.dashboard.directories.enabled = false;

	    bar.launcher.icon = "";
	    bar.workspaces.monitorSpecific = true;
	    bar.workspaces.show_icons = true;
	    bar.workspaces.show_numbered = false;
	    bar.workspaces.workspaceMask = false;
	    bar.workspaces.showWsIcons = false;

	    menus.clock.weather = {
		location = "Toronto";
		unit = "metric";
		enabled = false;
	    };
	    menus.clock.time = {
		military = true;
		hideSeconds = true;
	    };

	    theme.font = {
		name = "Ubuntu Nerd Font Propo";
		label = "Ubuntu Nerd Font Propo Light";
		style = "normal";
		size = "0.925rem";
		weight = 500;
	    };

	    theme.bar = {
		border.location = "none";
		enableShadow = false;
		floating = false;
		border_radius = "0.8em";
		outer_spacing = "0.8em";
		buttons.radius = "0.8em";
		transparent = false;
		menus.enableShadow = false;
		monochrome = true;
		buttons.monochrome = true;
		buttons.style = "default";
		buttons.workspaces.enableBorder = false;
		border.color = "#c4a7e7";
	    };

	    theme.osd = {
		enable = true;
		label = "#c4a7e7";
		icon = "#191724";
		bar_overflow_color = "#eb6f92";
		bar_empty_color = "#1f1d2e";
		bar_color = "#c4a7e7";
		icon_container = "#c4a7e7";
		bar_container = "#191724";
	    };
	};
  }; 
}

