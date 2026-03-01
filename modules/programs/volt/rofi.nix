{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.rofi = {
	enable = true;
	modes = [
	    "drun"
		"ssh"
		"combi"
		"run"
		"keys"
		"filebrowser"
	];
	font = "Iosevka Nerd Font Bold 14";
# Theme below is originally from DistroTube, however the original config has been extremely altered and then converted to Nix.
	theme = let
	    inherit (config.lib.formats.rasi) mkLiteral;
	in {
	    "*" = {
		background-color = mkLiteral "#1d1d1d";
		border-color     = mkLiteral "@active-background";
		text-color       = mkLiteral "#f8f8f2";
		spacing          = 3;
	    };
	    "#prompt" = {
		padding          = mkLiteral "4px";
		background-color = mkLiteral "#d84e4a";
		text-color       = mkLiteral "#1d1d1d";
		border-radius    = mkLiteral "2px";
	    };
	    "#inputbar" = {
		spacing = 0;
		padding = mkLiteral "1px";
		children = map mkLiteral [ "prompt" "entry" ];
	    };

	    "#entry" = {
		padding = mkLiteral "4px 4px";
		expand  = false;
		width   = mkLiteral "10em";
	    };
	    "#element.selected.normal" = {
		background-color = mkLiteral "#d84e4a";
		text-color       = mkLiteral "#1d1d1d";
	    };

	    "#element.alternate.normal" = {
		background-color = mkLiteral "#1d1d1d";
		text-color       = mkLiteral "#f8f8f2";
	    };
	    "#window" = {
		border  = 1;
		padding = 10;
	    };

	    "#listview" = {
		fixed-height = 0;
		border       = mkLiteral "2px dash 0px 0px";
		spacing      = 2;
		scrollbar    = true;
		padding      = mkLiteral "2px 0px 0px";
	    };

	    "#scrollbar" = {
		width        = 0;
		border       = 0;
		handle-width = 0;
		padding      = 0;
	    };

	    "#sidebar" = {
		border = mkLiteral "2px dash 0px 0px";
	    };
	    "#button.selected" = {
		background-color = mkLiteral "#c5c8c6";
		text-color       = mkLiteral "#000000";
	    };

	    "#case-indicator" = {
		spacing = 0;
	    };

	    "element-text" = {
		background-color = mkLiteral "inherit";
		text-color       = mkLiteral "inherit";
	    };
	};

    };

}

