{ pkgs, username, hostname, ... }:

{
    services.xserver.enable = true; # don't use x11, but needed for xwayland fallback

    # Syncthing setup for surge
    services.syncthing = {
        enable = true;
        user = username;
        dataDir = "/home/${username}/Sync";
        configDir = "/home/${username}/.config/syncthing";
        openDefaultPorts = true;
    };

    # Filetransfer
    services.usbmuxd.enable = true;

    services.printing.enable = true;
    services.libinput.enable = true; # trackpad

    # Graphics settings
    hardware.graphics.enable = true; # graphics acceleration

    programs.sway.enable = true; # ALSO INSTALLED WITH HOME MANAGER, BUT THIS IS HERE FOR SDDM TO RECOGNIZE IT.
    security.polkit.enable = true; # Security

    # Laptop Power Saving
    services.thermald.enable = true; # Helps cooling with Intel CPUs

    # Optimization
    services.auto-cpufreq = {
        enable = true;

        settings = {
            battery = {
                governor = "powersave";
                turbo = "auto";

                # Charging limits
                charge_start_threshold = 75;
                charge_stop_threshold = 80;
            };

            charger = {
                governor = "performance";
                turbo = "auto";
            };
        };
    };

    powerManagement.powertop.enable = true; # Intel power management

    # allow myself to ssh into my laptop from surge
    services.openssh = {
        enable = true;

        settings = {
            PasswordAuthentication = true; 
            KbdInteractiveAuthentication = false;
        };
    };

    environment.systemPackages = with pkgs; [
        python313 # for CS class :)
        kdePackages.kamoso # KDE camera
        powertop # the binary
        brightnessctl # brightness
        sddm-chili-theme # the package for the theme i set in ../../hosts/volt/configuration.nix
    ]; 
}

