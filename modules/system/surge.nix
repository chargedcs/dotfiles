{ pkgs, username, hostname, inputs, lib, ... }:

{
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
        opencode # coding harness
        amdgpu_top # monitor GPU while running AI

        # Misc
        sddm-astronaut # SDDM theme
        gamescope # compositor
        krita # painting
        sbctl # secure boot control
    ];

    # local AI
    services.ollama = {
        enable = true;
        package = pkgs.ollama-rocm;
        # rocmOverrideGfx = "11.0.0";
        environmentVariables = {
            OLLAMA_FLASH_ATTENTION = "1";
            OLLAMA_KV_CACHE_TYPE = "q8_0";
            OLLAMA_CONTEXT_LENGTH = "30720"; # 30k token context limit
            OLLAMA_MAX_LOADED_MODELS = "1"; # only run one model at a time
            OLLAMA_KEEP_ALIVE = "2m"; # turn off the model after 2 minutes
        };
    };

    # accessing it
    services.open-webui = {
        enable = true;
        host = "0.0.0.0";
        port = 8080;
        environment = {
            OLLAMA_BASE_URL = "http://127.0.0.1:11434";
        };
    };

    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8080 ];
}
