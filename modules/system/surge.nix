{ pkgs, username, hostname, inputs, ... }:

{
    boot = { 
        loader.timeout = 3; # 3 second wait time
        supportedFilesystems = [ "ntfs" ]; # NTFS support 
    };

    programs.hyprland.enable = true; # hyprland for surge
    programs.dms-shell.enable = true; # dank material shell for niri | the configuration for it isn't in this repo since I basically use the defaults
    programs.xwayland.enable = true; # idk bro

    # for winboat
    virtualisation.docker.enable = true;
    users.users.${username}.extraGroups = ["docker"];

    services.hardware.openrgb.enable = true; # fan RGB colours
    networking.networkmanager.wifi.powersave = false; # stop powersaving on wifi
    hardware.openrazer.enable = true; # razer mouse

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
        lmstudio # (nonfree) installing models and running a server
        opencode-desktop # code agent
        amdgpu_top # monitor GPU while running AI

        # Misc
        sddm-astronaut # SDDM theme
        gamescope # compositor
        krita # painting
    ];

    # Open WebUI
    services.open-webui = {
        enable = true;
        host = "0.0.0.0";
        port = 8080;
        environment = {
            OPENAI_API_BASE_URL = "http://127.0.0.1:1234/v1";
            OPENAI_API_KEY = "lm-studio";
        };
    };

    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8080 ]; # allow for the UI to be accessed over Tailscale
}
