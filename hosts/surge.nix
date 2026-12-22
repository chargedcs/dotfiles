###############################################
#      /  /       charged                     #
#   /        /    --------                    #
#  /          /   Find me through my website: #
#  /          /   charged1.ca 	              #
#   /        /    --------                    #
#      /  /       Please read before you use. #
###############################################

{ config, lib, pkgs, ... }:

let
  sddmTheme =
    (pkgs.catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      font = "Ubuntu Sans";
      fontSize = "11";
      background = "backgrounds/surge.jpg";
      loginBackground = true;
    }).overrideAttrs
      (old: {
        postInstall = (old.postInstall or "") + ''
          install -Dm644 ${../assets/wallpapers/surge.jpg} \
            "$out/share/sddm/themes/catppuccin-mocha-mauve/backgrounds/surge.jpg"
        '';
      });

  cursorTheme = "capitaine-cursors-white";
  cursorSize = 24;

  westonIni = (pkgs.formats.ini { }).generate "weston.ini" {
    libinput = {
      enable-tap = config.services.libinput.mouse.tapping;
      left-handed = config.services.libinput.mouse.leftHanded;
    };
    keyboard = {
      keymap_model = config.services.xserver.xkb.model;
      keymap_layout = config.services.xserver.xkb.layout;
      keymap_variant = config.services.xserver.xkb.variant;
      keymap_options = config.services.xserver.xkb.options;
    };
    output = {
      name = "DP-1";
      mode = "1920x1080@144";
    };
  };
in
{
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
    theme = "catppuccin-mocha-mauve"; # SDDM theme, installed via systemPackages below
    settings = {
      General = {
        GreeterEnvironment = "XCURSOR_THEME=${cursorTheme},XCURSOR_SIZE=${toString cursorSize},XCURSOR_PATH=/run/current-system/sw/share/icons";
      };
      Theme = {
        CursorTheme = cursorTheme;
        CursorSize = cursorSize;
      };
      Wayland = {
        CompositorCommand = "${lib.getExe pkgs.weston} --shell=kiosk -c ${westonIni}";
      };
    };
  };

  # Ensure Weston also inherits the cursor theme and lookup path.
  systemd.services.display-manager.environment = {
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize;
    XCURSOR_PATH = "/run/current-system/sw/share/icons";
  };

  environment.systemPackages = [
    sddmTheme
    # Provide a `default` cursor fallback for Qt6/libwayland-cursor on SDDM.
    (pkgs.writeTextDir "share/icons/default/index.theme" ''
      [Icon Theme]
      Inherits=${cursorTheme}
    '')
  ];

  # needed to fix screen capture through OBS on Niri
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
}
