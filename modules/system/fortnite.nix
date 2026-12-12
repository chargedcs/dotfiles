{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  nyx = inputs.chaotic.unrestrictedPackages.${pkgs.stdenv.hostPlatform.system};
  # shortcut: Epic requires 0.134.0, use the Nyx package again when it catches up.
  launcherBase =
    if lib.versionOlder nyx.epic-games-launcher.version "0.134.0" then
      let
        version = "0.134.0+gbf12404";
        src = pkgs.fetchurl {
          url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/0.134.0%2Bgbf12404/Linux/EpicGamesLauncher-x86_64.AppImage?launcherfilename=EpicGamesLauncher-x86_64.AppImage";
          hash = "sha256-ioc7iCLSI9WW7iVOiUISyX/7Y/PG0fYdyOXD2qfBTk0=";
        };
      in
      nyx.epic-games-launcher.override {
        appimageTools = pkgs.appimageTools // {
          extract = args: pkgs.appimageTools.extract (args // { inherit version src; });
          wrapType2 = args: pkgs.appimageTools.wrapType2 (args // { inherit version src; });
        };
      }
    else
      nyx.epic-games-launcher;

  # GE-Proton's bundled xkbcommon 0.9.2 breaks SDL3's input path on NixOS.
  launcher =
    let
      wrappedLauncher = pkgs.writeShellApplication {
        name = "epic-games-launcher";
        runtimeInputs = [ pkgs.coreutils ];
        text = ''
          runtimeDir="''${HOME:-}/.local/share/com.epicgames.eglv2/compat/runtime"
          for library in "$runtimeDir"/GE-Proton*/files/lib/*/libxkbcommon.so.0.9.2; do
            if [ -f "$library" ]; then
              mv -f -- "$library" "$library.disabled"
            fi
          done
          exec ${launcherBase}/bin/epic-games-launcher "$@"
        '';
      };
    in
    pkgs.symlinkJoin {
      name = "epic-games-launcher-with-input-library-fix";
      paths = [ launcherBase ];
      postBuild = ''
        rm -f "$out/bin/epic-games-launcher"
        ln -s ${wrappedLauncher}/bin/epic-games-launcher "$out/bin/epic-games-launcher"
      '';
    };

  eacBinary = "/usr/local/bin/easyanticheat_eos";
  eacLibraries = [ pkgs.systemd pkgs.stdenv.cc.cc.lib ];
in
{
  # The regular systemd-boot installer uses the CachyOS-signed EFI binary.
  systemd.package = nyx.systemd_cachyos-eac;

  boot = {
    kernelPackages = nyx.linuxPackages_cachyos-eac-bin;

    kernelParams = [
      "lockdown=integrity"
      "module.sig_enforce=1"
      "intel_iommu=on" # EAC checks for this argument even on AMD.
      "iommu.passthrough=0"
      "sysctl.kernel.kexec_load_disabled=1"
    ];
  };

  security.lsm = lib.mkForce [ "landlock" "lockdown" "yama" "integrity" "bpf" ];
  environment.systemPackages = [ launcher nyx.linux_cachyos-eac-bin.enroll pkgs.tpm2-tools ];

  # Keep Nyx's on-demand EAC service in the main system instead of a specialisation.
  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  programs.nix-ld = {
    enable = true;
    libraries = eacLibraries;
  };

  systemd.tmpfiles.rules = [
    "d /usr/local/bin 0755 root root -"
    "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
  ];

  systemd.sockets.easyanticheat_eos = {
    wantedBy = [ "sockets.target" ];
    socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
  };

  systemd.services.easyanticheat_eos = {
    description = "Easy Anti-Cheat (Epic Online Services)";
    requires = [ "easyanticheat_eos.socket" ];
    startLimitIntervalSec = 10;
    startLimitBurst = 20;
    unitConfig.ConditionPathExists = eacBinary;
    environment = {
      EAC_MODE_SERVICE = "1";
      NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
      NIX_LD_LIBRARY_PATH = lib.makeLibraryPath eacLibraries;
    };
    serviceConfig = {
      ExecStart = eacBinary;
      Type = "notify";
      NonBlocking = true;
      TimeoutStartSec = 10;
    };
  };
}
