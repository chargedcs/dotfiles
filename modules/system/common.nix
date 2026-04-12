{ pkgs, username, inputs, ... }:

{
    time.timeZone = "America/Toronto";

    # locale
    i18n = {
        defaultLocale = "en_CA.UTF-8";

        # extra options the line above may have missed
        extraLocaleSettings = {
            LC_ADDRESS = "en_CA.UTF-8";
            LC_IDENTIFICATION = "en_CA.UTF-8";
            LC_MEASUREMENT = "en_CA.UTF-8";
            LC_MONETARY = "en_CA.UTF-8";
            LC_NAME = "en_CA.UTF-8";
            LC_NUMERIC = "en_CA.UTF-8";
            LC_PAPER = "en_CA.UTF-8";
            LC_TELEPHONE = "en_CA.UTF-8";
            LC_TIME = "en_CA.UTF-8";
        };
    };

    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # internet
    networking.networkmanager.enable = true;

    # uses variable
    users.users.${username} = {
        isNormalUser = true;
        extraGroups = [ "wheel" "networkmanager" "input" "libvirtd" "openrazer" ]; #openrazer, libvirtd are only for surge
    };

    services.xserver.enable = true; # don't use x11, but needed for xwayland fallback

    services.tailscale.enable = true; # to access server without port forwarding

    security.rtkit.enable = true; # audio related iirc

    programs.fish.enable = true; # Fish is also enabled in home manager, but is listed here as the line below requires it. 
    users.defaultUserShell = pkgs.fish;

    # Browsers, I mainly use Firefox, however Brave is there as a Chromium based fallback.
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

    # Keyring
    services.gnome.gnome-keyring.enable = true;

    # Fonts
    fonts.packages = with pkgs; [
        noto-fonts-color-emoji
        ubuntu-sans
        ubuntu-sans-mono
        nerd-fonts.ubuntu
        nerd-fonts.jetbrains-mono
        hack-font
        nerd-fonts.iosevka
    ];

    # Allow non-free :(
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [
        # LEGEND
        # [cross] --> copyleft/non-copyfree certified
        # [cross | alternative] --> see above + copyfree.org certified licensed alternative
        # [check] --> fully copyfree.org certified licensed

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
        cmake # initally needed by emacs, but I'd assume this is useful for other compilation

        # FOSS clients for proprietary software
        telegram-desktop # application is open source, it connects to Telegram however, which is proprietary
        prismlauncher # the launcher itself is free software, but it manages Minecraft, which isnt

        # Media
        feh # [check]
        mpv # video player

        # Themes
        capitaine-cursors # cursor theme [cross]

        # File Management
        pcmanfm # minimal file manager that isn't affiliated with any desktop environment
        lsd # fancy ls replacement with colours and stuff
        kdePackages.ark # KDE's archive tool 

        # Android USB tethering tools
        android-tools
        scrcpy # Android screen mirroring software [cross]

        # Open source conversation
        element-desktop # FOSS Discord alternative [cross]
        gajim # XMPP clients [cross]

        # Free & source games!
        luanti # FOS Minecraft alternative [cross]
        supertux # FOS Super Mario Bros alternative [cross]
        supertuxkart # FOS Mario Kart alternative [cross]

        # My own program :)
        inputs.cysinfo.packages.${pkgs.system}.default

        # Misc Packages:
        curl # downloads files from specified URLs [check]
        git # version control software [cross | got]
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
        sshfs # direct [cross]
        nerdfetch # for fun [check]
    ];

    # For below
    programs.fuse.userAllowOther = true;

    fileSystems = {
        # Mounting org files
        "/home/${username}/.extra" = {
            device = "${username}@jolt:/mnt/nextcloud-data/files/Extra";
            fsType = "fuse.sshfs";
            options = [
                "noauto"
                "x-systemd.automount"
                "x-systemd.idle-timeout=600"
                "_netdev"
                "reconnect"
                "ServerAliveInterval=15"
                "IdentityFile=/home/${username}/.ssh/id_ed25519"
                "allow_other"
                "uid=1000"
                "gid=1000"
            ];
        };
    };
}

