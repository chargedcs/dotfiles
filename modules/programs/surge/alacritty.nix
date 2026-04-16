{
  config,
  pkgs,
  nixDotsDirectory,
  ...
}:

{
  programs.alacritty = {
    enable = true;
    settings = {
      window.opacity = 1;
      window.dynamic_padding = true;

      font = {
        normal = {
          family = "Agave Permissive Nerd Font";
          style = "Regular";
        };
        bold = {
          family = "Agave Permissive Nerd Font";
          style = "Bold";
        };
        italic = {
          family = "Agave Permissive Nerd Font";
          style = "Italic";
        };
        size = 14;
      };
      cursor = {
        style = {
          blinking = "Never";
        };
      };
      colors = {
        primary = {
          background = "#222222";
          bright_foreground = "#ffffff";
          foreground = "#f8f8f2";
        };
        cursor = {
          cursor = "CellForeground";
          text = "CellBackground";
        };
        selection = {
          background = "#595959";
          text = "CellForeground";
        };
        vi_mode_cursor = {
          cursor = "CellForeground";
          text = "CellBackground";
        };
        line_indicator = {
          background = "None";
          foreground = "None";
        };
        search = {
          focused_match = {
            background = "#ffb86c";
            foreground = "#44475a";
          };
          matches = {
            background = "#50fa7b";
            foreground = "#44475a";
          };
        };
        hints = {
          start = {
            background = "#f1fa8c";
            foreground = "#282a36";
          };
          end = {
            background = "#282a36";
            foreground = "#f1fa8c";
          };
        };
      };
    };
  };
}
