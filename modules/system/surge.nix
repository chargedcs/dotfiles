{
pkgs,
username,
hostname,
inputs,
config,
...
}:

{
    boot = {
        # surge passthrough
        initrd.kernelModules = [
            "vfio_pci"
            "vfio"
            "vfio_iommu_type1"
        ];

        kernelParams = [
            "amd_iommu=on" # surge passthrough
            "iommu=pt" # surge passthrough
            "vfio-pci.ids=1002:7480,1002:ab30" # surge passthrough
            "initcall_blacklist=sysfb_init" # surge passthrough
            "video=efifb:off" # surge passthrough
            "video=simplefb:off" # surge passthrough
        ];

        # surge passthrough
        extraModulePackages = [ config.boot.kernelPackages.kvmfr ];
        kernelModules = [ "kvmfr" ];
    };

    # surge passthrough
    systemd.tmpfiles.rules = [
        "f /dev/shm/looking-glass 0660 ${username} ${username} -"
    ];

    imports = [
        inputs.niri.nixosModules.niri
    ];

    programs.hyprland.enable = true; # hyprland for surge
    programs.niri.enable = true; # niri for surge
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

        # Misc
        sddm-astronaut # SDDM theme
        gamescope # compositor
        krita # painting
        xwayland-satellite # running X11 on niri
        feishin # navidrome
        looking-glass-client # accessing the vm
    ];
}
