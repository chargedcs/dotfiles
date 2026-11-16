{
  imports = [ ../common/alacritty.nix ];

  programs.alacritty.settings = {
    window.opacity = 0.9;
    font = {
      normal.family = "JetbrainsMono Nerd Font";
      bold.family = "JetbrainsMono Nerd Font";
      italic.family = "JetbrainsMono Nerd Font";
      size = 13;
    };
    colors = {
      primary.background = "#1d1d1d";
      selection.background = "#21222c";
    };
  };
}
