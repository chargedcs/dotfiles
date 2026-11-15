{
pkgs,
username,
hostname,
inputs,
...
}:

{
    imports = [
        ./${hostname}.nix
        ./packages.nix
        ./claude.nix
        ./overlays.nix
        inputs.niri.nixosModules.niri
    ];

    # systemd-boot
    boot = {
        loader = {
            systemd-boot = {
                enable = true;
                consoleMode = "max"; # fix resolution
                configurationLimit = 3; # max 3 generations of rebuilds
            };

            efi.canTouchEfiVariables = true;
        };

        # Splash screen boot
        plymouth = {
            enable = true;
            theme = "bgrt"; # motherboard logo
        };

        consoleLogLevel = 3;

        # Parameters, such as quiet and splash
        kernelParams = [
            "quiet"
            "splash"
            "boot.shell_on_fail"
            "udev.log_priority=3"
            "rd.systemd.show_status=auto"
        ];
    };

    time.timeZone = "America/Toronto";

    # locale
    i18n = {
        defaultLocale = "fr_CA.UTF-8"; 

        extraLocaleSettings = {
            LC_ADDRESS = "fr_CA.UTF-8";
            LC_IDENTIFICATION = "fr_CA.UTF-8";
            LC_MEASUREMENT = "fr_CA.UTF-8";
            LC_MONETARY = "fr_CA.UTF-8";
            LC_NAME = "fr_CA.UTF-8";
            LC_NUMERIC = "fr_CA.UTF-8";
            LC_PAPER = "fr_CA.UTF-8";
            LC_TELEPHONE = "fr_CA.UTF-8";
            LC_TIME = "fr_CA.UTF-8";
        };
    };

    xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.common."org.freedesktop.impl.portal.FileChooser" = [ "gtk" ]; # fixing file chooser
    };

    nix.settings.experimental-features = [
        "nix-command"
        "flakes"
    ];

    # internet
    networking.hostName = hostname; 
    networking.networkmanager.enable = true;

    # uses variable
    users.users.${username} = {
        isNormalUser = true;
        extraGroups = [
            "wheel"
            "networkmanager"
            "input"
        ];
    };

    services.xserver.enable = true; # don't use x11, but needed for xwayland fallback

    services.tailscale.enable = true; # to access server without port forwarding

    security.rtkit.enable = true; # audio related iirc

    programs.fish.enable = true; # Fish is also enabled in home manager, but is listed here as the line below requires it.
    users.defaultUserShell = pkgs.fish;

    # Browsers, I mainly use Firefox.
    programs.firefox.enable = true;
    # KDE Connect to integrate with my phone.
    programs.kdeconnect.enable = true;
    # Done for Universal Android Debloater GUI
    programs.nix-ld.enable = true;

    programs.niri = {
        enable = true; # niri for surge & volt
        package = pkgs.niri;
    };

    # A service used to make file transfer with iOS and Android, see below for more packages on this subject.
    services.gvfs.enable = true;
    services.udisks2.enable = true;

    # Bluetooth
    services.blueman.enable = true;
    hardware.bluetooth.enable = true;

    # Fonts
    fonts.packages = with pkgs; [
        noto-fonts-color-emoji
        ubuntu-sans # fallback for no nerd
        ubuntu-sans-mono # font for common rofi
        nerd-fonts.ubuntu # main font for surge
        nerd-fonts.jetbrains-mono # main coding font for common
        hack-font
        nerd-fonts.iosevka # main font for volt
    ];

    # artcraft
    programs.craftapps = {
        enable = true;

        apps = {
            pdfcraft.enable = true; # acrobat
            wordcraft.enable = true; # word
            effectcraft.enable = true; # ae
            gridcraft.enable = true; # excel
            deckcraft.enable = true; # slides
        };
    };

    # home manager setup
    home-manager = {
        extraSpecialArgs = { inherit inputs hostname username; };
        users = {
            "${username}" = import ../../modules/home/common.nix;
        };
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "old";
    };  

    # 16 GB swapfile
    swapDevices = [ {
        device = "/var/lib/swapfile";
        size = 16*1024;
    } ];

    # The version I initially installed NixOS on, so configuration options are recognized.
    system.stateVersion = "25.05"; 
}
