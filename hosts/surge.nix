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
  sddmTheme = pkgs.sddm-astronaut.override {
    embeddedTheme = "purple_leaves";
    themeConfig = {
      Font = "Ubuntu Sans";
      HourFormat = "HH:mm";
      DateFormat = "dddd d MMMM";
      RoundCorners = "20";

      DimBackground = "0.1";
      DimBackgroundColor = "#11111b";
      HaveFormBackground = "true";
      PartialBlur = "true";
      FullBlur = "false";
      BlurMax = "64";
      Blur = "1.0";
      FormPosition = "center";

      HeaderTextColor = "#c4a7e7";
      DateTextColor = "#cba6f7";
      TimeTextColor = "#cdd6f4";

      FormBackgroundColor = "#1e1e2e";
      BackgroundColor = "#1e1e2e";

      LoginFieldBackgroundColor = "#11111b";
      PasswordFieldBackgroundColor = "#11111b";
      LoginFieldTextColor = "#cdd6f4";
      PasswordFieldTextColor = "#cdd6f4";
      UserIconColor = "#c4a7e7";
      PasswordIconColor = "#c4a7e7";

      PlaceholderTextColor = "#a6adc8";
      WarningColor = "#f38ba8";

      LoginButtonTextColor = "#ffffff";
      LoginButtonBackgroundColor = "#8a63d2";
      SystemButtonsIconsColor = "#cdd6f4";
      SessionButtonTextColor = "#cdd6f4";
      VirtualKeyboardButtonTextColor = "#cdd6f4";

      DropdownTextColor = "#cdd6f4";
      DropdownSelectedBackgroundColor = "#8a63d2";
      DropdownBackgroundColor = "#1e1e2e";

      HighlightTextColor = "#11111b";
      HighlightBackgroundColor = "#cba6f7";
      HighlightBorderColor = "#c4a7e7";

      HoverUserIconColor = "#cba6f7";
      HoverPasswordIconColor = "#cba6f7";
      HoverSystemButtonsIconsColor = "#cba6f7";
      HoverSessionButtonTextColor = "#cba6f7";
      HoverVirtualKeyboardButtonTextColor = "#cba6f7";
    };
  };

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
    theme = "sddm-astronaut-theme"; # SDDM theme, installed via systemPackages below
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
