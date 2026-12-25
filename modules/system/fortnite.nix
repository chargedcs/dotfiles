{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  nyx = inputs.chaotic.unrestrictedPackages.${pkgs.stdenv.hostPlatform.system};
  epicRelease = lib.importJSON ./epic-games-release.json;
  epicVersion = lib.head (lib.splitString "+" epicRelease.version);
  # Override nixpkgs' .deb package with the pinned Epic release when nixpkgs lags behind.
  launcherBase = pkgs.epic-games-launcher.override (
    let
      # EAC can fail under forced WoW64 mode, and vkd3d-proton's descriptor heap
      # path faults in SQC (data) on RADV during Fortnite GPUSkinCache updates.
      baseArgs = {
        extraEnv = {
          PROTON_USE_WOW64 = "0";
          VKD3D_CONFIG = "no_descriptor_heap";
        };
      };
      epicSrc = pkgs.fetchurl {
        url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/${
          lib.replaceStrings [ "+" ] [ "%2B" ] epicRelease.version
        }/Linux/EpicGamesLauncher-x86_64.deb";
        inherit (epicRelease) hash;
      };
    in
    if lib.versionOlder pkgs.epic-games-launcher.version epicVersion then
      baseArgs
      // {
        fetchurl =
          args:
          if lib.hasSuffix "EpicGamesLauncher-x86_64.deb" args.url then epicSrc else pkgs.fetchurl args;
        stdenv = pkgs.stdenv // {
          mkDerivation =
            args:
            pkgs.stdenv.mkDerivation (
              args
              // lib.optionalAttrs (args.pname or "" == "epic-games-launcher-unwrapped") {
                version = epicVersion;
              }
            );
        };
        steam = pkgs.steam // {
          buildRuntimeEnv =
            args:
            pkgs.steam.buildRuntimeEnv (
              args
              // lib.optionalAttrs (args.pname or "" == "epic-games-launcher") {
                version = epicVersion;
              }
            );
        };
      }
    else
      baseArgs
  );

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

  rocketLeagueOffline = pkgs.writeShellApplication {
    name = "rocket-league-offline";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gnused
      pkgs.steam.run
    ];
    text = ''
      compatDir="''${HOME:-}/.local/share/com.epicgames.eglv2/compat"
      dataPath="$compatDir/compatdata/Sugar"
      batPath="$dataPath/pfx/drive_c/Program Files/BakkesMod/RunRocketLeagueOffline.bat"
      bmExe="$dataPath/pfx/drive_c/Program Files/BakkesMod/BakkesMod.exe"
      rlExe="''${HOME:-}/Games/rocketleague/Binaries/Win64/RocketLeague.exe"

      if [ ! -f "$bmExe" ] || [ ! -f "$batPath" ]; then
        printf '%s\n' "BakkesMod is not installed in $dataPath/pfx/drive_c/Program Files/BakkesMod" >&2
        exit 1
      fi
      if [ ! -f "$rlExe" ]; then
        printf '%s\n' "Rocket League binary not found at $rlExe" >&2
        exit 1
      fi

      protonDir=""
      if [ -f "$dataPath/config_info" ]; then
        protonDir="$(sed -n '4p' "$dataPath/config_info")"
      fi
      if [ ! -x "$protonDir/proton" ]; then
        for candidate in "$compatDir"/runtime/GE-Proton*; do
          if [ -x "$candidate/proton" ]; then
            protonDir="$candidate"
          fi
        done
      fi
      if [ ! -x "$protonDir/proton" ]; then
        printf '%s\n' "No GE-Proton runtime found in $compatDir/runtime" >&2
        exit 1
      fi

      # GE-Proton's bundled xkbcommon 0.9.2 breaks SDL3's input path on NixOS.
      for library in "$protonDir"/files/lib/*/libxkbcommon.so.0.9.2; do
        if [ -f "$library" ]; then
          mv -f -- "$library" "$library.disabled"
        fi
      done

      export STEAM_COMPAT_DATA_PATH="$dataPath"
      export STEAM_COMPAT_CLIENT_INSTALL_PATH="$compatDir/runtime"
      export PROTON_USE_WOW64=0

      exec steam-run "$protonDir/proton" waitforexitandrun cmd.exe /c \
        'C:\Program Files\BakkesMod\RunRocketLeagueOffline.bat' "$@"
    '';
  };

  rocketLeagueOfflineDesktop = pkgs.makeDesktopItem {
    name = "rocket-league-offline";
    desktopName = "Rocket League (Offline + BakkesMod)";
    comment = "Launch Rocket League without Easy Anti-Cheat alongside BakkesMod";
    exec = "rocket-league-offline";
    categories = [ "Game" ];
    terminal = false;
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
  environment.systemPackages = [
    launcher
    rocketLeagueOffline
    rocketLeagueOfflineDesktop
    nyx.linux_cachyos-eac-bin.enroll
    pkgs.tpm2-tools
  ];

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
