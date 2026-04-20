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
      window.opacity = 0.975;
      window.dynamic_padding = true;

      font = {
        normal = {
          family = "JetBrains Mono Nerd Font";
          style = "Regular";
        };
        bold = {
          family = "JetBrains Mono Nerd Font";
          style = "Bold";
        };
        italic = {
          family = "JetBrains Mono Nerd Font";
          style = "Italic";
        };
        size = 12;
      };
      cursor = {
        style = {
          blinking = "Never";
        };
      };
      colors = {
        bright = {
          black = "#44475a";
          blue = "#d6acff";
          cyan = "#a4ffff";
          green = "#69ff94";
          magenta = "#ff92df";
          red = "#ff6e6e";
          white = "#ffffff";
          yellow = "#ffffa5";
        };
        normal = {
          black = "#0d0d0d";
          blue = "#bd93f9";
          cyan = "#8be9fd";
          green = "#50fa7b";
          magenta = "#ff79c6";
          red = "#ff5555";
          white = "#f8f8f2";
          yellow = "#f1fa8c";
        };
        primary = {
          background = "#12121c";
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
