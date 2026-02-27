{ pkgs, username, hostname, ... }:

{
    services.xserver.enable = true; # don't use x11, but needed for xwayland fallback

    # syncthing setup for surge
    services.syncthing = {
        enable = true;
        user = username;
        dataDir = "/home/${username}/Sync";
        configDir = "/home/${username}/.config/syncthing";
        openDefaultPorts = true;
    };

    # filetransfer
    services.usbmuxd.enable = true;

    services.printing.enable = true;
    services.libinput.enable = true;

    # Graphics settings
    hardware.graphics.enable = true; # graphics acceleration

    # KDE Plasma (not really a DE user, it's here until I have the time to configure a WM for this laptop.
    services.desktopManager.plasma6.enable = true;
}

