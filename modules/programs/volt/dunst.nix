{ config, pkgs, nixDotsDirectory, ... }:

{
    services.dunst = {
	enable = true;
	settings = {
	    global = {
		monitor = 0;
		follow = "none";
		width = 300;
		height = 300;
		origin = "top-right";
		offset = "15x29";
		scale = 0;
		notification_limit = 0;
		transparency = 5;
		separator_height = 2;
		padding = 2;
		horizontal_padding = 6;
		text_icon_padding = 0;
		frame_width = 3;
		frame_color = "#d84e4a";
		separator_color = "frame";
		sort = "no";
		idle_threshold = 0;
		font = "Iosevka Nerd Font 12";
		line_height = 3;
		markup = "full";
		format = "<b>%s</b>\\n%b";
		alignment = "center";
		vertical_alignment = "center";
		show_age_threshold = -1;
		ellipsize = "middle";
		ignore_newline = "no";
		stack_duplicates = true;
		hide_duplicate_count = true;
		show_indicators = "no";
		word_wrap = "yes";
		icon_position = "off";
		browser = "firefox";
		title = "Dunst";
		class = "Dunst";
		corner_radius = 5;
		ignore_dbusclose = false;
	    };

	    urgency_low = {
		frame_color = "#d77777";
		foreground = "#d77777";
		background = "#1d1d1d";
		timeout = 4;
	    };

	    urgency_normal = {
		frame_color = "#d84e4a";
		foreground = "#d84e4a";
		background = "#1d1d1d";
		timeout = 6;
	    };

	    urgency_critical = {
		frame_color = "#d22222";
		foreground = "#d22222";
		background = "#1d1d1d";
		timeout = 8;
	    };
	};
    };
}

