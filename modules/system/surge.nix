{ pkgs, username, hostname, ... }:

{
    programs.hyprland.enable = true; # hyprland for surge

    services.hardware.openrgb.enable = true; # fan RGB colours
    hardware.openrazer.enable = true; # razer mouse

    # syncthing setup for surge
    services.syncthing = {
        enable = true;
        user = username;
        dataDir = "/home/${username}/Sync";
        configDir = "/home/${username}/.config/syncthing";
        openDefaultPorts = true;
    };

    # improve Steam game performance
    programs.gamemode.enable = true;

    # virt-manager
    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    # filetransfer
    services.usbmuxd.enable = true;

    services.cpu-autofreq.enable = true; # temps

    # games
    programs.steam.enable = true;

    # Graphics settings
    hardware.graphics = {
        enable = true; # graphics acceleration
        enable32Bit = true; # needed for Steam
    };

    # Functionality with packages to make my keyboard software work:
    services.udev = {
        packages = with pkgs; [
            qmk
            qmk-udev-rules 
            qmk_hid
            via
            vial
        ];
    };

    # surge specific
    environment.systemPackages = with pkgs; [
        # Razer:
        openrazer-daemon # backend daemon
        polychromatic # frontend application

	# Misc
	sddm-astronaut
	gamescope
	emacs-gptk
    ]; 
}

