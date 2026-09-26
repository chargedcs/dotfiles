###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

{ lib, pkgs, username, ... }:

{
    # Setup Greetd
    # I used this to help me: https://discourse.nixos.org/t/how-do-i-make-hyprland-work-with-greetd-or-ly-if-possible/70826/3 
    services.greetd = {
        enable = true;

        settings = {
            default_session = {
                command = lib.mkDefault "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'systemd-run --user --scope --unit=niri niri' --user-menu --user-menu-min-uid 1000";
                user = username;
            };
        };
    }; 
}

