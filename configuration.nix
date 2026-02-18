###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

{ config, lib, pkgs, inputs, ... }:

let
userVar = "sougato"; # username, set as a variable for easy access later 
in

{
    imports =
	[ 
	/etc/nixos/hardware-configuration.nix # hardcoded, but hardware configuration is usually here anyway
	    inputs.home-manager.nixosModules.default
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

    networking.hostName = "surge"; 
    networking.networkmanager.enable = true;  

# Enable flakes
    nix.settings.experimental-features = ["nix-command" "flakes"];

# Set your time zone.
    time.timeZone = "America/Toronto";

# X11, I think this is used only for xwayland right now
    services.xserver.enable = true;

# Setup SDDM
    services.displayManager.sddm = {
	enable = true;
	wayland = {
	    enable = true; # force wayland version of SDDM
	};
	package = pkgs.kdePackages.sddm; # specify which package to use as SDDM

# Dependencies for SDDM
	    extraPackages = with pkgs; [
	    kdePackages.qtsvg
		kdePackages.qtmultimedia
		kdePackages.qtvirtualkeyboard
	    ];
	theme = "sddm-astronaut-theme"; # SDDM theme, this is a package
    };

    services.hardware.openrgb.enable = true; # RGB software, I use this for my CPU cooler fans' RGB
	services.auto-cpufreq.enable = true; # software to automatically optimise CPU performance
	hardware.openrazer.enable = true; # Service to manage Razer hardware

	hardware.bluetooth.enable = true; # Bluetooth
	services.blueman.enable = true; # Blueman is a piece of software to manage Bluetooth devices

# SYNCTHING
	services.syncthing = {
	    enable = true;
	    user = "${userVar}";
	    dataDir = "/home/${userVar}/Pictures/sy";
	    configDir = "/home/${userVar}/.config/syncthing";
	    openDefaultPorts = true;
	};


    programs.gamemode.enable = true; # game optimization software for steam
	programs.hyprland.enable = true; # required by home manager, as it is not configured in Nix 

	users.users.${userVar} = {
	    isNormalUser = true;
	    extraGroups = [ "wheel" "networkmanager" "input" "libvirtd" "openrazer"]; # user groups
# - wheel: sudo permissions
# - networkmanager: internet access
# - libvirtd: virt manager
# - openrazer: Razer support
		packages = with pkgs; [ # unused part, but kept anyway for future use
		tree
		];
	};

    programs.fish.enable = true; # Fish is also enabled in home manager, but is listed here as the line below requires it.
	users.defaultUserShell = pkgs.fish;

# Browsers, I mainly use Firefox, however Brave is there as a Chromium based fallback.
    programs.firefox.enable = true;
# KDE Connect to integrate with my phone.
    programs.kdeconnect.enable = true;

# Done for Universal Android Debloater GUI
    programs.nix-ld.enable = true;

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

# virt-manager and required services with it
    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

# A service used to make file transfer with iOS and Android, see below for more packages on this subject.
    services.usbmuxd.enable = true;
    services.gvfs.enable = true;
    services.udisks2.enable = true;

    environment.systemPackages = with pkgs; [
# Packages for seamless file transfer with Android and iOS:
	ifuse 
	    libimobiledevice 
	    simple-mtpfs
	    jmtpfs 

# Required for home manager, since these programs are not configured in Nix:
	    emacs-pgtk # wayland version of emacs

# Packages to get Jekyll: a markdown to HTML site maker working:
	    ruby
	    bundler
	    jekyll

# Proprietary (nonfree) software:
	    discord 
	    spotify 

# Wayland screenshot software:
	    gscreenshot # GUI 
	    wl-clipboard # required for gscreenshot to copy screenshot

# Compilers:
	    gcc # initially needed by nvim, but I'd assume this is useful for other compilation
	    cmake # initally needed by emacs, but I'd assume this is useful for other compilation

# Razer:
	    openrazer-daemon # backend daemon
	    polychromatic # frontend application

# FOSS clients for proprietary software
	    telegram-desktop # application is open source, it connects to Telegram however, which is proprietary
	    prismlauncher # the launcher itself is free software, but it manages Minecraft, which isnt

# Media
	    sxiv # photo viewer
	    mpv # video player

# Themes
	    sddm-astronaut # needed by SDDM conf
	    capitaine-cursors # cursor theme

# File Management
	    pcmanfm # minimal file manager that isn't affiliated with any desktop environment
	    easytag # MP3 info editor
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
	    superTux # FOS Super Mario Bros alternative
	    superTuxKart # FOS Mario Kart alternative

# Misc Packages:
	    wget # downloads files from specified URLs
	    git # version control software
	    swaybg # background setting tool for wayland
	    htop # fancy htop replacement
	    gamescope # used with steam for custom resolutions
	    xlsclients # used to see which programs are running under xorg, useful if you're on wayland trying to see what is xwayland
	    networkmanagerapplet # tray icon for wifi, etc.
	    cpu-x # system info via GUI, but mainly used by me for CPU temp
	    xdg-ninja # CLI tool used to help me see how XDG compliant my configs are
	    pavucontrol # GUI pulseaudio volume control
	    obs-studio # screen recording software
	    wdisplays # GUI display software for wayland
	    brave # Chromium based fallback browser
	    efibootmgr # EFI boot manager
	    ];

# Graphics settings
    hardware.graphics = {
	enable = true; # graphics acceleration
	enable32Bit = true; # needed for Steam
    };


# All fonts
    fonts.packages = with pkgs; [ 
	noto-fonts-color-emoji
	ubuntu-sans
	ubuntu-sans-mono
	nerd-fonts.ubuntu
	nerd-fonts.jetbrains-mono
	hack-font
    ];

# Allow proprietary software :(
	nixpkgs.config.allowUnfree = true;

# Steam (NONFREE)
	programs.steam.enable = true;

# Home manager setup
	home-manager = {
	extraSpecialArgs = {inherit inputs;usernameGiven = "${userVar}";};
	users = {
	"${userVar}" = import ./home.nix;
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

# Do not change, need to find out why, though
	system.stateVersion = "25.05"; 
}

