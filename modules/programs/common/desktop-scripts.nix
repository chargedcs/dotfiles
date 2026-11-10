{ pkgs, ... }:
{
    # writeShellApplication supplies dependencies and checks the scripts at build time.
    home.packages = map (name: pkgs.writeShellApplication {
        inherit name;
        runtimeInputs = with pkgs; [ rofi gscreenshot systemd hyprlock niri hyprland sway firefox coreutils ];
        text = builtins.readFile ../../../assets/rofi/${name}.sh;
    }) [ "rofi-gscreenshot" "rofi-sleep" "rofi-wr" ];
}
