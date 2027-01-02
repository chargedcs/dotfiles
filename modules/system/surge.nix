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
  openrgbSleepMarker = "/run/openrgb-rgb-sleeping";
  openrgbLockFile = "/run/openrgb-rgb.lock";
  timeoutBin = "${pkgs.coreutils}/bin/timeout";
  flockBin = "${pkgs.util-linux}/bin/flock";
  saveOpenrgbProfile = ''
    ${pkgs.coreutils}/bin/rm -f "${openrgbTmpFile}" "${openrgbTmpFiltered}"
    if ${timeoutBin} 5 ${openrgbBin} --nodetect --save-profile "${openrgbTmpName}" && [ -s "${openrgbTmpFile}" ]; then
      if ${lib.getExe pkgs.jq} '.controllers |= map(select(.name == "B650M GAMING PLUS WIFI"))' "${openrgbTmpFile}" > "${openrgbTmpFiltered}" \
        && ${lib.getExe pkgs.jq} -e '.controllers | length == 1' "${openrgbTmpFiltered}" >/dev/null 2>&1; then
        ${pkgs.coreutils}/bin/mv -f "${openrgbTmpFiltered}" "${openrgbProfileFile}"
      fi
    fi
    ${pkgs.coreutils}/bin/rm -f "${openrgbTmpFile}" "${openrgbTmpFiltered}"
  '';
  openrgbRestore = pkgs.writeShellScript "openrgb-rgb-restore" ''
    set -u
    exec 9>"${openrgbLockFile}"
    ${flockBin} -w 15 9 || exit 0
    if [ -e "${openrgbSleepMarker}" ]; then
      # Let the IT5701 controller finish waking after S3 before sending HID updates.
      ${pkgs.coreutils}/bin/sleep 0.5
    fi

    found=0
    for _ in $(${pkgs.coreutils}/bin/seq 1 30); do
      if ${timeoutBin} 5 ${openrgbBin} --nodetect --list-devices 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q "B650M GAMING PLUS WIFI"; then
        found=1
        break
      fi
      ${pkgs.coreutils}/bin/sleep 0.5
    done

    if [ "$found" -eq 0 ]; then
      echo "B650M GAMING PLUS WIFI not detected via OpenRGB server" >&2
      exit 0
    fi

    if [ -s "${openrgbProfileFile}" ] && ${lib.getExe pkgs.jq} -e '.controllers | length == 1' "${openrgbProfileFile}" >/dev/null 2>&1; then
      if ${timeoutBin} 5 ${openrgbBin} --nodetect --profile "${openrgbProfileName}"; then
        ${pkgs.coreutils}/bin/rm -f "${openrgbSleepMarker}"
      else
        echo "Failed to restore OpenRGB profile ${openrgbProfileName}" >&2
      fi
    else
      # Seed ARGB header sizes (defaults are 0) and match the rear case fan pink.
      if ${timeoutBin} 5 ${openrgbBin} --nodetect -d "B650M" -z 0 -sz 24 -z 1 -sz 24 \
        && ${timeoutBin} 5 ${openrgbBin} --nodetect -d "B650M" -m Direct -c E503AC; then
        ${saveOpenrgbProfile}
        ${pkgs.coreutils}/bin/rm -f "${openrgbSleepMarker}"
      else
        echo "Failed to initialize B650M OpenRGB lighting" >&2
      fi
    fi
  '';
  openrgbSaveAndOff = pkgs.writeShellScript "openrgb-rgb-save-and-off" ''
    set -u
    exec 9>"${openrgbLockFile}"
    ${flockBin} -w 10 9 || exit 0
    if ! ${timeoutBin} 5 ${openrgbBin} --nodetect --list-devices 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q "B650M GAMING PLUS WIFI"; then
      exit 0
    fi

    # Avoid overwriting the saved profile with black if a previous resume failed.
    if [ ! -e "${openrgbSleepMarker}" ]; then
      # Save only the motherboard controller so Keychron/Razer stay untouched.
      ${saveOpenrgbProfile}
    fi

    ${pkgs.coreutils}/bin/touch "${openrgbSleepMarker}"
    if ! ${timeoutBin} 5 ${openrgbBin} --nodetect -d "B650M" -m Direct -c 000000; then
      echo "Failed to turn off B650M OpenRGB lighting" >&2
    fi
    # Let openrgb.service finish flushing the HID write before SIGTERM on shutdown.
    ${pkgs.coreutils}/bin/sleep 0.25
  '';
in
{
  imports = [ ./ai.nix ./fortnite.nix ];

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
  # Don't use powerManagement.powerDownCommands here: NixOS also runs it in post-boot.service
  # on shutdown/reboot, racing openrgb-rgb-state.service ExecStop.
  powerManagement.resumeCommands = ''
    ${pkgs.coreutils}/bin/sleep 0.5
    ${timeoutBin} 15 ${pkgs.systemd}/bin/systemctl restart openrgb.service openrgb-rgb-state.service || true
  '';
  systemd.services.openrgb-rgb-sleep = {
    description = "Save B650M OpenRGB lighting and turn it off before sleep";
    before = [ "sleep.target" ];
    wantedBy = [ "sleep.target" ];
    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = 15;
      WorkingDirectory = openrgbStateDir;
      ExecStart = openrgbSaveAndOff;
    };
  };
  systemd.services.openrgb-rgb-state = {
    description = "Restore B650M OpenRGB lighting and turn it off on shutdown";
    bindsTo = [ "openrgb.service" ];
    partOf = [ "openrgb.service" ];
    after = [ "openrgb.service" ];
    wantedBy = [
      "multi-user.target"
      "openrgb.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStopSec = 15;
      WorkingDirectory = openrgbStateDir;
      ExecStart = openrgbRestore;
      ExecStop = openrgbSaveAndOff;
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
