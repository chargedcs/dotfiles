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
        inputs.spicetify-nix.nixosModules.default
    ];

    # systemd-boot
    boot = {
        loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
            systemd-boot.consoleMode = "max"; # fix resolution for systemd-boot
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
        extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
        config.common.default = "*";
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
            "libvirtd"
            "openrazer"
        ]; # openrazer, libvirtd are only for surge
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

    # Allow non-free :(
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [
        # Packages for seamless file transfer with Android and iOS:
        ifuse
        libimobiledevice
        simple-mtpfs
        jmtpfs

        # Packages to get Jekyll: a markdown to HTML site maker working:
        ruby
        bundler
        jekyll

        # Proprietary (nonfree) software:
        discord # communication [cross | discord.com/app]
        spotify # music [cross | open.spotify.com]

        # Wayland screenshot software:
        gscreenshot # GUI
        wl-clipboard # required for gscreenshot to copy screenshot

        # Compilers:
        gcc # initially needed by nvim, but I'd assume this is useful for other compilation [cross | libc]
        musl # permissive alternative to the above :) [check]
        cmake # initially needed by Emacs, but I'd assume this is useful for other compilation

        # FOSS clients for proprietary software
        telegram-desktop # application is open source, it connects to Telegram however, which is proprietary
        prismlauncher # the launcher itself is free software, but it manages Minecraft, which isn't

        # Media
        mpv # video player
        swayimg # img viewer specifically for wayland

        # Themes
        capitaine-cursors # cursor theme

        # File Management
        pcmanfm # minimal file manager that isn't affiliated with any desktop environment
        lsd # fancy ls replacement with colours and stuff
        kdePackages.ark # KDE's archive tool

        # Android USB tethering tools
        android-tools
        scrcpy # Android screen mirroring software

        # Open source conversation
        element-desktop # FOSS Discord alternative
        gajim # XMPP clients

        # Free & source games!
        luanti # FOS Minecraft alternative
        supertux # FOS Super Mario Bros alternative

        # Syncing
        rclone # mounting remote filesystems
        openrsync # to send to OpenBSD

        # Presentations
        presenterm # terminal slides!
        kitty # terminal to render images in presenterm

        # My own program :)
        inputs.cysinfo.packages.${pkgs.stdenv.hostPlatform.system}.default

        # Misc Packages:
        curl # downloads files from specified URLs
        git # version control software
        swaybg # background setting tool for wayland
        bottom # fancy top replacement
        xlsclients # used to see which programs are running under xorg, useful if you're on wayland trying to see what is xwayland
        networkmanagerapplet # tray icon for wifi, etc.
        cpu-x # system info via GUI, but mainly used by me for CPU temp
        xdg-ninja # CLI tool used to help me see how XDG compliant my configs are
        pavucontrol # GUI pulseaudio volume control
        obs-studio # screen recording software
        wdisplays # GUI display software for wayland
        efibootmgr # EFI boot manager
        dwt1-shell-color-scripts # DistroTube colour scripts :)
    ];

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

    # spicetify config
    programs.spicetify =
        let
            spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        in
            {
            enable = true;

            enabledExtensions = with spicePkgs.extensions; [
                shuffle # shuffle+
                beautifulLyrics # nice lyric page
                fullScreen # nice fullscreen
                betterGenres # shows the genre you're listening to
                allOfArtist # playlist with all songs of an artist
            ];

            enabledCustomApps = with spicePkgs.apps; [
                marketplace # just to browse
                lyricsPlus # needed for fullScreen
            ];

            # enabledSnippets = with spicePkgs.snippets; [];

            # theme = spicePkgs.themes.hazy; # background as album cover, with UI elements blurred
        };

    # 16 GB swapfile
    swapDevices = [ {
        device = "/var/lib/swapfile";
        size = 16*1024;
    } ];

    # The version I initially installed NixOS on, so configuration options are recognized.
    system.stateVersion = "25.05"; 
}
