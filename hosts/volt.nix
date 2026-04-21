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
            # systemd-boot.consoleMode = "max"; # fix resolution for systemd-boot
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

    # Setup Greetd
    # I used this to help me: https://discourse.nixos.org/t/how-do-i-make-hyprland-work-with-greetd-or-ly-if-possible/70826/3 
    services.greetd = {
        enable = true;

        settings = {
            default_session = {
                command = lib.mkDefault "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'systemd-run --user --scope --unit=sway sway' --user-menu --user-menu-min-uid 1000";
                user = username;
            };
        };
    }; 

    # 16 GB swapfile
    swapDevices = [ {
        device = "/var/lib/swapfile";
        size = 16*1024;
    } ];

    # Do not change, need to find out why, though
    system.stateVersion = "25.05"; 
}

