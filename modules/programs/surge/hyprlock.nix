{ lib, pkgs, ... }:

let
  themeDir = "${pkgs.sddm-astronaut}/share/sddm/themes/sddm-astronaut-theme";

  # Pre-composite SDDM's partial-blur panel and tint icons directly from the theme package.
  # Values match hosts/surge.nix (DimBackground=0.1 #11111b, FormBackground=#1e1e2e @ 0.3,
  # FormPosition=center width=1/2.5, PartialBlur=true).
  hyprlockAssets =
    pkgs.runCommand "surge-hyprlock-assets"
      {
        nativeBuildInputs = [ pkgs.imagemagick ];
      }
      ''
        mkdir -p "$out"

        magick "${themeDir}/Backgrounds/purple_leaves.png" \
          -resize 1920x1080^ -gravity center -extent 1920x1080 \
          base1080.png

        magick base1080.png -fill '#11111b' -colorize 10% base_dim.png

        magick base1080.png -crop 768x1080+576+0 +repage \
          -virtual-pixel edge -blur 0x20 \
          -fill '#11111b' -colorize 10% \
          -fill '#1e1e2e' -colorize 30% \
          panel.png

        magick base_dim.png panel.png -geometry +576+0 -compose over -composite "$out/bg.png"

        for name in User Password2; do
          magick -background none -density 384 "${themeDir}/Assets/''${name}.svg" \
            -resize 128x128 -alpha extract -background '#c4a7e7' -alpha shape \
            "$out/''${name}.png"
        done

        for name in Shutdown Reboot Suspend Hibernate; do
          magick -background none -density 384 "${themeDir}/Assets/''${name}.svg" \
            -resize 128x128 -alpha extract -background '#cdd6f4' -alpha shape \
            "$out/''${name}.png"
        done
      '';

  mkSystemButton =
    {
      name,
      icon,
      x,
      command,
    }:
    {
      image = {
        monitor = "";
        path = "${hyprlockAssets}/${icon}.png";
        size = 38;
        rounding = 0;
        border_size = 0;
        position = "${toString x}, -367";
        halign = "center";
        valign = "center";
        zindex = 3;
        onclick = command;
      };
      label = {
        monitor = "";
        text = name;
        color = "rgb(cdd6f4)";
        font_size = 10;
        font_family = "Ubuntu Sans";
        position = "${toString x}, -401";
        halign = "center";
        valign = "center";
        zindex = 3;
      };
    };

  systemButtons = map mkSystemButton [
    {
      name = "Shutdown";
      icon = "Shutdown";
      x = -138;
      command = "systemctl poweroff";
    }
    {
      name = "Reboot";
      icon = "Reboot";
      x = -46;
      command = "systemctl reboot";
    }
    {
      name = "Suspend";
      icon = "Suspend";
      x = 46;
      command = "systemctl suspend";
    }
    {
      name = "Hibernate";
      icon = "Hibernate";
      x = 138;
      command = "systemctl hibernate";
    }
  ];
in
{
  # Override only Surge's hyprlock layout to match its SDDM purple_leaves theme.
  programs.hyprlock.settings = lib.mkForce {
    general = {
      hide_cursor = false;
      ignore_empty_input = true;
    };

    background = [
      {
        monitor = "";
        path = "${hyprlockAssets}/bg.png";
        color = "rgb(1e1e2e)";
        blur_passes = 0;
      }
    ];

    shape = [
      # Username pill
      {
        monitor = "";
        size = "384, 39";
        color = "rgba(17, 17, 27, 0.2)";
        rounding = 20;
        border_size = 0;
        position = "0, -56";
        halign = "center";
        valign = "center";
        zindex = 1;
      }
      # Login button pill (visual match; Enter submits the password field)
      {
        monitor = "";
        size = "384, 39";
        color = "rgba(138, 99, 210, 0.2)";
        rounding = 20;
        border_size = 0;
        position = "0, -203";
        halign = "center";
        valign = "center";
        zindex = 1;
      }
    ];

    input-field = [
      {
        monitor = "";
        size = "384, 39";
        outline_thickness = 2;
        dots_size = 0.2;
        dots_spacing = 0.2;
        dots_center = true;
        # Qt applies background opacity (0.2) to the border too, softening #c4a7e7.
        outer_color = "rgba(196, 167, 231, 0.2)";
        inner_color = "rgba(17, 17, 27, 0.2)";
        font_family = "Ubuntu Sans Bold";
        font_color = "rgb(cdd6f4)";
        fade_on_empty = false;
        placeholder_text = "";
        hide_input = false;
        rounding = 20;
        check_color = "rgba(203, 166, 247, 0.7)";
        fail_color = "rgba(243, 139, 168, 0.8)";
        fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
        capslock_color = "rgba(203, 166, 247, 0.8)";
        position = "0, -114";
        halign = "center";
        valign = "center";
        zindex = 1;
      }
    ];

    image = [
      {
        monitor = "";
        path = "${hyprlockAssets}/User.png";
        size = 15;
        rounding = 0;
        border_size = 0;
        position = "-163, -56";
        halign = "center";
        valign = "center";
        zindex = 3;
      }
      {
        monitor = "";
        path = "${hyprlockAssets}/Password2.png";
        size = 15;
        rounding = 0;
        border_size = 0;
        position = "-163, -114";
        halign = "center";
        valign = "center";
        zindex = 3;
      }
    ]
    ++ map (b: b.image) systemButtons;

    label = [
      # Time
      {
        monitor = "";
        text = ''cmd[update:1000] date +"%H:%M"'';
        color = "rgb(cdd6f4)";
        font_size = 124;
        font_family = "Ubuntu Sans ExtraBold";
        position = "0, 299";
        halign = "center";
        valign = "center";
        zindex = 2;
      }
      # Date
      {
        monitor = "";
        text = ''cmd[update:43200000] LC_TIME=en_CA.UTF-8 date +"%A %-d %B"'';
        color = "rgb(cba6f7)";
        font_size = 27;
        font_family = "Ubuntu Sans ExtraBold";
        position = "0, 178";
        halign = "center";
        valign = "center";
        zindex = 2;
      }
      # Username
      {
        monitor = "";
        text = "$USER";
        color = "rgb(cdd6f4)";
        font_size = 13;
        font_family = "Ubuntu Sans Bold";
        position = "0, -56";
        halign = "center";
        valign = "center";
        zindex = 3;
      }
      # Login label
      {
        monitor = "";
        text = "Login";
        color = "rgba(255, 255, 255, 0.5)";
        font_size = 13;
        font_family = "Ubuntu Sans Bold";
        position = "0, -203";
        halign = "center";
        valign = "center";
        zindex = 3;
      }
      # Session label
      {
        monitor = "";
        text = ''cmd[update:3600000] printf 'Session (%s)' "''${XDG_CURRENT_DESKTOP:-niri}"'';
        color = "rgb(cdd6f4)";
        font_size = 10;
        font_family = "Ubuntu Sans";
        position = "0, -477";
        halign = "center";
        valign = "center";
        zindex = 3;
      }
    ]
    ++ map (b: b.label) systemButtons;
  };
}
