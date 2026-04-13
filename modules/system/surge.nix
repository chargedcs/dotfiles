{ pkgs, username, hostname, ... }:

{
    programs.hyprland.enable = true; # hyprland for surge

    # trying dwm for a bit
    nixpkgs.overlays = [
        (final: prev: {
            dwm = prev.dwm.overrideAttrs (old: {
                src = /home/${username}/.config/suckless/dwm;
                buildInputs = old.buildInputs ++ [ pkgs.libxcursor ];
            });
        })
    ];

    services.xserver = {
        #enable = true; # already enabled in common.nix
        windowManager.dwm.enable = true;
    };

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

    # games
    programs.steam.enable = true;

    # Graphics settings
    hardware.graphics = {
        enable = true; # graphics acceleration
        enable32Bit = true; # needed for Steam
    };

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

    # surge specific
    environment.systemPackages = with pkgs; [
        # Razer:
        openrazer-daemon # backend daemon
        polychromatic # frontend application

        # Misc
        sddm-astronaut
        gamescope
        puddletag
        krita

        # for dwm
        fastcompmgr# compositor
        xclip# clipboard
        scrot# screenshot
        slock# suckless locking

        # for kakoune
        kakoune # the editor itself
        kakoune-lsp# server manager
        pyright # python server
        nil # nix server 
        vscode-langservers-extracted # html server
        tmux # for window management
        fzf # fzf plugin
        wakatime-cli # wakapi for kakoune

        clang-tools # C server | REMOVE ON BSD


        # testing
        ladybird
    ]; 
}

