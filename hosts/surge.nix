###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

{ pkgs, ... }:

{
    # Setup SDDM
    services.displayManager.sddm = {
        enable = true;
        wayland = {
            enable = true; # force wayland version of SDDM
        };
        package = pkgs.kdePackages.sddm; # specify which package to use as SDDM

        # Dependencies for SDDM
        extraPackages = with pkgs; [
            kdePackages.qtsvg
            kdePackages.qtmultimedia
            kdePackages.qtvirtualkeyboard
        ];
        theme = "sddm-astronaut-theme"; # SDDM theme, this is a package
    };

    # needed to fix screen capture through OBS on Niri
    xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
    };
}

