{ pkgs, inputs, ... }:
let
    # Remove this backport once the nixpkgs pin includes the build_info.json fix
    # for Discord's switch away from the legacy module loader.
    discordPackage = pkgs.discord.override {
        unwrappedDiscord = (pkgs.discord.unwrappedDiscord.override {
            disableUpdates = false;
        }).overrideAttrs (old: {
            stageModules = "${pkgs.coreutils}/bin/true";
            postInstall = old.postInstall + ''
                discordRoot="$out/opt/Discord"
                ${pkgs.lib.getExe pkgs.jq} --arg root "$discordRoot/modules" \
                    '. + { disableUpdater: true, localModulesRoot: $root }' \
                    "$discordRoot/resources/build_info.json" > build_info.json
                install -m444 build_info.json "$discordRoot/resources/build_info.json"
            '';
        });
    };

    # Remove this temporary workaround once jacopone/antigravity-nix merges
    # PR #183 (https://github.com/jacopone/antigravity-nix/pull/183) and flake.lock
    # is updated past rev 687e190d8b35eeba4511aaffce75265866d09241.
    # Future agents: check whether upstream pkgs/package.nix sets binaryRelPath
    # to "antigravity-app" for Antigravity 2.0, then delete this patch and
    # restore inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.default.
    antigravitySrc = pkgs.applyPatches {
        name = "antigravity-nix-patched";
        src = inputs.antigravity-nix;
        postPatch = ''
            substituteInPlace pkgs/package.nix \
                --replace-quiet \
                'binaryRelPath = if isIde then "bin/antigravity-ide" else "antigravity";' \
                'binaryRelPath = if isIde then "bin/antigravity-ide" else "antigravity-app";'
        '';
    };
    antigravityPackage = pkgs.callPackage "${antigravitySrc}/pkgs/google-antigravity2.nix" { };
in
{
    environment.systemPackages = with pkgs; [
        # Packages for seamless file transfer with Android and iOS:
        ifuse
        libimobiledevice

        # Packages to get Jekyll: a markdown to HTML site maker working:
        ruby
        bundler
        jekyll

        # Proprietary (nonfree) software:
        discordPackage # communication [cross | discord.com/app]
        spotify # music
        # soloist # CLI for Spotify

        # deepmind
        antigravityPackage

        # Wayland screenshot software:
        gscreenshot # GUI
        wl-clipboard # required for gscreenshot to copy screenshot

        # Compilers:
        gcc # initially needed by nvim, but I'd assume this is useful for other compilation [cross | libc]
        musl # permissive alternative to the above :) [check]
        cmake # initially needed by Emacs, but I'd assume this is useful for other compilation

        # FOSS clients for proprietary software
        telegram-desktop # application is open source, it connects to Telegram however, which is proprietary

        # Media
        mpv # video player
        swayimg # img viewer specifically for wayland
        losslesscut # video editor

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

        # Hardware
        cpu-x # system info via GUI, but mainly used by me for CPU temp
        wdisplays # GUI display software for wayland
        gparted # partition manager
        bottom # fancy top replacement
        networkmanagerapplet # tray icon for wifi, etc.
        pavucontrol # GUI pulseaudio volume control

        # X11
        xwayland-satellite # running X11 on niri
        xlsclients # used to see which programs are running under xorg, useful if you're on wayland trying to see what is xwayland

        # music
        sonora # music streaming client
        spotifast # Spotify client

        # My own program :)
        inputs.cysinfo.packages.${pkgs.stdenv.hostPlatform.system}.default

        # self hosted sync
        notesnook # note taking client
        opencloud-desktop # sync

        # Misc Packages:
        curl # downloads files from specified URLs
        git # version control software
        swaybg # background setting tool for wayland
        xdg-ninja # CLI tool used to help me see how XDG compliant my configs are
        obs-studio # screen recording software
        efibootmgr # EFI boot manager
        dwt1-shell-color-scripts # DistroTube colour scripts :)
        tor-browser # private browser
        appimage-run # appimage launceher
    ];

}
