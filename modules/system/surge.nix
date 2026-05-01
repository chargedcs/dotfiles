{
pkgs,
username,
hostname,
inputs,
...
}:

{
    imports = [
        inputs.niri.nixosModules.niri
    ];

    programs.hyprland.enable = true; # hyprland for surge
    programs.niri.enable = true; # niri for surge
    programs.dms-shell.enable = true; # dank material shell for niri

    services.hardware.openrgb.enable = true; # fan RGB colours
    hardware.openrazer.enable = true; # razer mouse

    # improve Steam game performance
    programs.gamemode.enable = true;

    # virt-manager
    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    # filetransfer
    services.usbmuxd.enable = true;

    # games [NONFREE]
    programs.steam.enable = true;

    # Graphics settings
    hardware.graphics = {
        enable = true; # graphics acceleration
        enable32Bit = true; # needed for Steam
    };

    # Functionality with packages to make my keyboard software work:
    services.udev.packages = with pkgs; [
        qmk
        qmk-udev-rules
        qmk_hid
        via
        vial
    ];

    # surge specific
    environment.systemPackages = with pkgs; [
        # Razer:
        openrazer-daemon # backend daemon
        polychromatic # frontend application

        # Misc
        sddm-astronaut
        gamescope
        krita
    ];
}
