{ config, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
in
{
  programs.rofi = {
    enable = true;
    settings.modes = [
      "drun"
      "ssh"
      "combi"
      "run"
      "keys"
      "filebrowser"
    ];

    # Adapted from DistroTube's theme, then extensively modified and converted to Nix.
    theme = {
      "*" = {
        border-color = mkLiteral "@active-background";
        text-color = mkLiteral "#f8f8f2";
        spacing = 3;
      };
      "#prompt" = {
        padding = mkLiteral "4px";
        border-radius = mkLiteral "2px";
      };
      "#inputbar" = {
        spacing = 0;
        padding = mkLiteral "1px";
        children = map mkLiteral [
          "prompt"
          "entry"
        ];
      };
      "#entry" = {
        padding = mkLiteral "4px 4px";
        expand = false;
        width = mkLiteral "10em";
      };
      "#element.alternate.normal".text-color = mkLiteral "#f8f8f2";
      "#window" = {
        border = 1;
        padding = 10;
      };
      "#listview" = {
        fixed-height = 0;
        border = mkLiteral "2px dash 0px 0px";
        spacing = 2;
        scrollbar = true;
        padding = mkLiteral "2px 0px 0px";
      };
      "#scrollbar" = {
        width = 0;
        border = 0;
        handle-width = 0;
        padding = 0;
      };
      "#sidebar".border = mkLiteral "2px dash 0px 0px";
      "#button.selected" = {
        background-color = mkLiteral "#c5c8c6";
        text-color = mkLiteral "#000000";
      };
      "#case-indicator".spacing = 0;
      "element-text" = {
        background-color = mkLiteral "inherit";
        text-color = mkLiteral "inherit";
      };
    };
  };
}
