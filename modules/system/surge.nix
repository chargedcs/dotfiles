{ pkgs, username, hostname, inputs, lib, ... }:

{
    imports = [ ./ai.nix ];

    boot = { 
        loader = {
            timeout = 3; # 3 second wait time

            # secure boot
            systemd-boot.enable = lib.mkForce false;
        };

        # secure boot
        lanzaboote = {
            enable = true;
            pkiBundle = "/var/lib/sbctl";
        };

        supportedFilesystems = [ "ntfs" ]; # NTFS support 
    };

    programs.hyprland.enable = false; # hyprland for surge
    programs.dux-shell.enable = true; # dank material shell for niri | the configuration for it isn't in this repo since I basically use the defaults
    programs.xwayland.enable = true; # idk bro

    # for winboat
    virtualisation.docker.enable = true;
    users.users.${username}.extraGroups = [ "docker" "libvirtd" "openrazer" ];

    services.hardware.openrgb.enable = true; # fan RGB colours
    networking.networkmanager.wifi.powersave = false; # stop powersaving on wifi
    # hardware.openrazer.enable = true; # razer mouse

    # improve Steam game performance
    programs.gamemode.enable = true;

    # virt-manager
    programs.virt-manager.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    virtualisation.libvirtd = {
        enable = true;

        qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = true;
            swtpm.enable = true;
        };
    }; 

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

        # AI
        opencode # coding harness
        amdgpu_top # monitor GPU while running AI

        # Misc
        sddm-astronaut # SDDM theme
        gamescope # compositor
        krita # painting
        sbctl # secure boot control
    ];

}
