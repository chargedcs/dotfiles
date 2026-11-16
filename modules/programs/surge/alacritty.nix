{
  imports = [ ../common/alacritty.nix ];

  programs.alacritty.settings = {
    window.opacity = 1;
    font = {
      normal.family = "JetBrains Mono Nerd Font";
      bold.family = "JetBrains Mono Nerd Font";
      italic.family = "JetBrains Mono Nerd Font";
      size = 12;
    };
    colors = {
      primary.background = "#121318";
      selection.background = "#595959";
    };
  };
}
