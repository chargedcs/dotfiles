{ config, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
in
{
  imports = [ ../common/rofi.nix ];

  programs.rofi = {
    settings.font = "Iosevka Nerd Font Bold 14";
    theme = {
      "*".background-color = mkLiteral "#1d1d1d";
      "#prompt" = {
        background-color = mkLiteral "#d84e4a";
        text-color = mkLiteral "#1d1d1d";
      };
      "#element.selected.normal" = {
        background-color = mkLiteral "#d84e4a";
        text-color = mkLiteral "#1d1d1d";
      };
      "#element.alternate.normal".background-color = mkLiteral "#1d1d1d";
    };
  };
}
