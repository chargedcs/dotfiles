{ config, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
in
{
  imports = [ ../common/rofi.nix ];

  programs.rofi = {
    settings.font = "Ubuntu Sans Mono Bold 12";
    theme = {
      "*".background-color = mkLiteral "#191724";
      "#prompt" = {
        background-color = mkLiteral "#c4a7e7";
        text-color = mkLiteral "#0d0d0d";
      };
      "#element.selected.normal" = {
        background-color = mkLiteral "#c4a7e7";
        text-color = mkLiteral "#000000";
      };
      "#element.alternate.normal".background-color = mkLiteral "#1c1f24";
    };
  };
}
