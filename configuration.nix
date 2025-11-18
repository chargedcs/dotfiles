{ config, lib, pkgs, inputs, ... }:

let
userVar = "sougato"; # SETUP USERNAME
in

{
    imports =
	[ 
	/etc/nixos/hardware-configuration.nix
	    inputs.home-manager.nixosModules.default
	];

    boot = {
	loader = {
	    systemd-boot.enable = true;
	    efi.canTouchEfiVariables = true;
	    systemd-boot.consoleMode = "max";
	    timeout = 0;
	};

	plymouth = {
	    enable = true;
	    theme = "bgrt";
	};

	consoleLogLevel = 3;
	initrd.verbose = false;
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

    nix.settings.experimental-features = ["nix-command" "flakes"];

# Set your time zone.
    time.timeZone = "America/Toronto";

    services.xserver.enable = true;
    services.displayManager.sddm = {
	enable = true;
	wayland = {
	    enable = true;
	};
	package = pkgs.kdePackages.sddm;
	extraPackages = with pkgs; [
	    kdePackages.qtsvg
		kdePackages.qtmultimedia
		kdePackages.qtvirtualkeyboard
	];
	theme = "sddm-astronaut-theme";
    };

    services.hardware.openrgb.enable = true;
    services.auto-cpufreq.enable = true;
    # SO FILE MANAGER CAN ACCESS PHONE:
    services.gvfs.enable = true;
    services.udisks2.enable = true;

    programs.gamemode.enable = true;
    programs.hyprland.enable = true; # REQUIRED BY HOME MANAGER

    users.users.${userVar} = {
	isNormalUser = true;
	extraGroups = [ "wheel" "networkmanager" "input" "libvirtd"]; 
	packages = with pkgs; [
	    tree
	];
    };

    programs.fish.enable = true; # Fish is also enabled in home manager, but is listed here as the line below requires it.
    users.defaultUserShell = pkgs.fish;

    programs.firefox.enable = true;

    # VIRT MANAGER
    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    environment.systemPackages = with pkgs; [
	emacs-pgtk # Read comment on line below
	    neovim # REQUIRED BY HOME MANAGER 
	    wget
	    git
	    swaybg
	    pcmanfm
	    btop
	    lsd
	    gcc # initially needed by nvim
	    gscreenshot
	    wl-clipboard
	    cmake # initally needed by emacs
	    capitaine-cursors
	    gamescope
	    xorg.xlsclients
	    discord #NONFREE
	    spotify # NONFREE
	    networkmanagerapplet
	    cpu-x
	    sddm-astronaut # needed by sddm conf
	    xdg-ninja
	    pavucontrol
	    obs-studio
	    sxiv
	    mpv
	    wdisplays
	    ruby # NEEDED BY JEKYLL
	    bundler # ^^^^
	    jekyll
	    telegram-desktop
	    kdePackages.ark 
	    easytag # mp3 info editor
	    # FOR PHONE
	    simple-mtpfs
	    jmtpfs
	    ];

    hardware.graphics.enable32Bit = true;

    fonts.packages = with pkgs; [ 
	noto-fonts-color-emoji
	ubuntu-sans
	ubuntu-sans-mono
	nerd-fonts.ubuntu
	nerd-fonts.jetbrains-mono
	hack-font
    ];

    nixpkgs.config.allowUnfree = true;

    programs.steam = {
	enable = true;
    };

    home-manager = {
	extraSpecialArgs = {inherit inputs;usernameGiven = "${userVar}";};
	users = {
	    "${userVar}" = import ./home.nix;
	};
	useGlobalPkgs = true;
	useUserPackages = true;
	backupFileExtension = "old";
    };

    swapDevices = [ {
	device = "/var/lib/swapfile";
	size = 16*1024;
    } ];

    system.stateVersion = "25.05"; 
}

