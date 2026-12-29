{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  openrgbBin = lib.getExe config.services.hardware.openrgb.package;
  openrgbStateDir = "/var/lib/OpenRGB";
  openrgbProfileDir = "${openrgbStateDir}/profiles";
  openrgbProfileName = "surge-motherboard";
  openrgbProfileFile = "${openrgbProfileDir}/${openrgbProfileName}.json";
  openrgbTmpName = "${openrgbProfileName}-tmp";
  openrgbTmpFile = "${openrgbProfileDir}/${openrgbTmpName}.json";
  openrgbTmpFiltered = "${openrgbProfileDir}/${openrgbProfileName}-filtered.json";
  saveOpenrgbProfile = ''
    ${pkgs.coreutils}/bin/rm -f "${openrgbTmpFile}" "${openrgbTmpFiltered}"
    if ${openrgbBin} --nodetect --save-profile "${openrgbTmpName}" && [ -s "${openrgbTmpFile}" ]; then
      if ${lib.getExe pkgs.jq} '.controllers |= map(select(.name == "B650M GAMING PLUS WIFI"))' "${openrgbTmpFile}" > "${openrgbTmpFiltered}" \
        && ${lib.getExe pkgs.jq} -e '.controllers | length == 1' "${openrgbTmpFiltered}" >/dev/null 2>&1; then
        ${pkgs.coreutils}/bin/mv -f "${openrgbTmpFiltered}" "${openrgbProfileFile}"
      fi
    fi
    ${pkgs.coreutils}/bin/rm -f "${openrgbTmpFile}" "${openrgbTmpFiltered}"
  '';
in
{
  imports = [ ./ai.nix ./fortnite.nix ./nhl24.nix ];

  boot = {
    loader.timeout = 3; # 3 second wait time
    supportedFilesystems = [ "ntfs" ]; # NTFS support
  };

  programs.hyprland.enable = false; # Retained alternative; the current session is Niri.
  programs.dux-shell.enable = true; # dank material shell for niri | the configuration for it isn't in this repo since I basically use the defaults
  programs.xwayland.enable = true; # idk bro

  # for winboat
  virtualisation.docker.enable = true;
  users.users.${username}.extraGroups = [
    "docker"
    "libvirtd"
    "openrazer"
  ];

  services.hardware.openrgb.enable = true; # fan RGB colours
  systemd.services.openrgb-rgb-state = {
    description = "Restore B650M OpenRGB lighting and turn it off on shutdown";
    requires = [ "openrgb.service" ];
    after = [ "openrgb.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStopSec = 15;
      WorkingDirectory = openrgbStateDir;
      ExecStart = pkgs.writeShellScript "openrgb-rgb-restore" ''
        set -euo pipefail
        for _ in $(${pkgs.coreutils}/bin/seq 1 30); do
          if ${openrgbBin} --nodetect --list-devices 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q "B650M GAMING PLUS WIFI"; then
            break
          fi
          ${pkgs.coreutils}/bin/sleep 0.5
        done

        if ! ${openrgbBin} --nodetect --list-devices 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q "B650M GAMING PLUS WIFI"; then
          echo "B650M GAMING PLUS WIFI not detected via OpenRGB server" >&2
          exit 0
        fi

        if [ -s "${openrgbProfileFile}" ] && ${lib.getExe pkgs.jq} -e '.controllers | length == 1' "${openrgbProfileFile}" >/dev/null 2>&1; then
          ${openrgbBin} --nodetect --profile "${openrgbProfileName}"
        else
          # Seed ARGB header sizes (defaults are 0) and match the rear case fan pink.
          ${openrgbBin} --nodetect -d "B650M" -z 0 -sz 24 -z 1 -sz 24
          ${openrgbBin} --nodetect -d "B650M" -m Direct -c E503AC
          ${saveOpenrgbProfile}
        fi
      '';
      ExecStop = pkgs.writeShellScript "openrgb-rgb-save-and-off" ''
        set -euo pipefail
        if ! ${openrgbBin} --nodetect --list-devices 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q "B650M GAMING PLUS WIFI"; then
          exit 0
        fi

        # Save only the motherboard controller so Keychron/Razer stay untouched.
        ${saveOpenrgbProfile}
        ${openrgbBin} --nodetect -d "B650M" -m Direct -c 000000
      '';
    };
  };
  networking.networkmanager.wifi.powersave = false; # stop powersaving on wifi
  # hardware.openrazer.enable = true; # razer mouse

  # improve Steam game performance
  programs.gamemode.enable = true;

  # virt-manager
  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  virtualisation.libvirtd = {
    enable = true;

    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };

  # filetransfer
  services.usbmuxd.enable = true;

  # games [NONFREE]
  programs.steam.enable = true;

  # Graphics settings
  hardware.graphics = {
    enable = true; # graphics acceleration
    enable32Bit = true; # needed for Steam
  };

  # Functionality with packages to make my keyboard software work:
  services.udev.packages = with pkgs; [
    qmk
    qmk-udev-rules
    qmk_hid
    via
    vial
  ];

  # surge specific
  environment.systemPackages = with pkgs; [
    # Razer:
    openrazer-daemon # backend daemon
    polychromatic # frontend application

    # AI
    opencode # coding harness
    opencode-desktop
    amdgpu_top # monitor GPU while running AI

    # Misc
    gamescope # compositor
    krita # painting
    sbctl # secure boot control
  ];

}
