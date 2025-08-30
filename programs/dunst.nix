{ config, pkgs, nixDotsDirectory, ... }:

{
    services.dunst = {
	enable = false;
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
		padding = 6;
		horizontal_padding = 6;
		text_icon_padding = 0;
		frame_width = 3;
		frame_color = "#c678dd";
		separator_color = "frame";
		sort = "no";
		idle_threshold = 0;
		font = "JetBrainsMono 10";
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
		frame_color = "#ffffff";
		foreground = "#ffffff";
		background = "#3c3836";
		timeout = 4;
	    };

	    urgency_normal = {
		frame_color = "#c678dd";
		foreground = "#ffffff";
		background = "#3c3836";
		timeout = 6;
	    };

	    urgency_critical = {
		frame_color = "#B7472A";
		foreground = "#B7472A";
		background = "#3c3836";
		timeout = 8;
	    };
	};
    };
}

