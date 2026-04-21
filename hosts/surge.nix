###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

{ config, lib, pkgs, inputs, username, hostname, ... }:

{
    # systemd-boot
    boot = {
        loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
            systemd-boot.consoleMode = "max"; # fix resolution for systemd-boot
            timeout = 0; # skip systemd-boot and go straight to splash
        };

        # Splash screen boot
        plymouth = {
            enable = true;
            theme = "bgrt"; # motherboard logo
        };

        consoleLogLevel = 3;
        initrd.verbose = false;

        # Parameters, such as quiet and splash
        kernelParams = [
            "quiet"
            "splash"
            "boot.shell_on_fail"
            "udev.log_priority=3"
            "rd.systemd.show_status=auto"
        ];
    };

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

    # 16 GB swapfile
    swapDevices = [ {
        device = "/var/lib/swapfile";
        size = 16*1024;
    } ];

    # Do not change, need to find out why, though
    system.stateVersion = "25.05"; 
}

