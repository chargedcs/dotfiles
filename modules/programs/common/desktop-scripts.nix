{ pkgs, ... }:
let
    humantype = pkgs.writeShellApplication {
        name = "humantype";
        runtimeInputs = with pkgs; [ python3 wtype wl-clipboard ];
        text = ''
            exec python3 "${../../../assets/scripts/humantype.py}" "$@"
        '';
    };
in
{
    # writeShellApplication supplies dependencies and checks the scripts at build time.
    home.packages = (map (name: pkgs.writeShellApplication {
        inherit name;
        runtimeInputs = with pkgs; [ rofi gscreenshot systemd hyprlock niri hyprland sway firefox coreutils ];
        text = builtins.readFile ../../../assets/rofi/${name}.sh;
    }) [ "rofi-gscreenshot" "rofi-sleep" "rofi-wr" ]) ++ [ humantype ];
}
