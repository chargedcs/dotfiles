{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.hyprlock = {
        enable = true;
        # NOT ORIGINALLY MY CONIFG, THIS CONFIG IS A MODIFIED AND NIX CONVERTED VERSION OF THE FOLLOWING: https://github.com/catppuccin/hyprlock/blob/main/hyprlock.conf
        settings = {
            general = {
                disable_loading_bar = true;
                hide_cursor = true;
            };
            background = [
                {
                    monitor = "";
                    path = "$HOME/Pictures/mwall.jpg";
                    blur_passes = 0;
                    color = "$base";
                }
            ];
            label = [
                {
                    monitor = "";
                    text = "$TIME";
                    color = "$text";
                    font_size = 90;
                    font_family = "$font";
                    position = "-300, 0";
                    halign = "right";
                    valign = "center";
                }
                {
                    monitor = "";
                    text = ''cmd[update:43200000] date +"%A, %d %B %Y"'';
                    color = "$text";
                    font_size = 25;
                    font_family = "$font";
                    position = "300, 0";
                    halign = "left";
                    valign = "center";
                }
            ];
            image = [
                {
                    monitor = "";
                    path = "$HOME/Pictures/profile.jpg";
                    size = 100;
                    border_color = "$accent";
                    position = "0, 75";
                    halign = "center";
                    valign = "center";
                }
            ];
            input-field = [
                {
                    monitor = "";
                    size = "300, 60";
                    outline_thickness = 4;
                    dots_size = 0.2;
                    dots_spacing = 0.2;
		dots_center = true;
		outer_color = "$accent";
		inner_color = "$surface0";
		font_color = "$text";
		fade_on_empty = false;
		placeholder_text = "Enter Password to Continue.";
		hide_input = false;
		check_color = "$accent";
		fail_color = "$red";
		fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
		capslock_color = "$yellow";
		position = "0, -47";
		halign = "center";
		valign = "center";
	    }
	    ];
	};
    }; 
}

