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


        ## FREDOTS PROJECT ##
        # More info on the repo I have for it on Codeberg.
        # dwm is also in this file, near the top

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
        black # python formatting/indenting
        shfmt # sh/ksh/bash formatting/indenting

        # for kakoune, but not copyfree | may contain Apache/weak copyleft
        clang-tools # C server | a part of OpenBSD [Apache 2.0, LLVM]
        nixfmt # Nix formatting/indenting | realistically won't be needed on BSD [MPL]
        prettier # HTML/CSS formatting/inndenting | mostly copyfree, has 1 or 2 MPL deps

        # testing
        ladybird # an effort to make a fully permissively licensed browser

        #####################
    ]; 
}

