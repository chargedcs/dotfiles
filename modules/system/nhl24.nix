{ pkgs, ... }:

let
  python = pkgs.python3.withPackages (ps: [ ps.tkinter ]);
  nhl24 = pkgs.clangStdenv.mkDerivation {
    pname = "nhl24-pc";
    version = "0.9.2b-2026-11-13";

    # Native Linux packaging from HajDEO/nhl24pc PR #27.
    src = pkgs.fetchgit {
      url = "https://github.com/lilrags16/nhl24pc.git";
      rev = "34c266844db46bff429999cd7bb6aede5b3f4481";
      fetchSubmodules = false;
      hash = "sha256-YebuSu2GbNe2emA8PA/lCH07zI0Nm6KzqjvU7leA/Kc=";
      postCheckout = ''
        # The Vulkan loader and KosmicKrisp submodules are used only on macOS.
        mapfile -t submodules < <(git -C "$out" config -f .gitmodules --get-regexp '^submodule\..*\.path$' |
          cut -d ' ' -f2- | grep -vE '^externals/(mesa-kosmickrisp|vulkan-loader)$')
        git -C "$out" submodule update --init --recursive --depth 1 --jobs 8 -- "''${submodules[@]}"
      '';
    };

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      makeWrapper
      python3
    ];
    buildInputs = with pkgs; [
      alsa-lib
      ffmpeg
      libdecor
      libGL
      libpulseaudio
      libx11
      libxcb
      libxcursor
      libxext
      libxfixes
      libxi
      libxkbcommon
      libxrandr
      libxscrnsaver
      libxtst
      pipewire
      systemdMinimal
      util-linux
      wayland
      wayland-protocols
    ];

    # Backport the upstream fix for saves left mounted after a crash.
    postPatch =
      let
        saveFix = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/HajDEO/nhl24pc/619dd55f953c7d8847a58aee920fd840d4aacddd/src/core/libraries/save_data/save_instance.cpp";
          hash = "sha256-RdZqGtqw+r/HxabFCh3QHQNAp7U6N9XnDpLF7KjR95c=";
        };
      in
      ''
        install -m644 ${saveFix} src/core/libraries/save_data/save_instance.cpp
        substituteInPlace CMakeLists.txt \
          --replace-fail "add_subdirectory(externals)" $'find_package(FFmpeg 5.1.2 REQUIRED MODULE)\nadd_subdirectory(externals)'
      '';

    preConfigure = ''
      cmakeFlagsArray+=("-DCMAKE_MODULE_PATH=$PWD/cmake" "-DFETCHCONTENT_SOURCE_DIR_FMT=$PWD/externals/fmt")
    '';

    cmakeFlags = [
      "-DENABLE_DISCORD_RPC=OFF"
      "-DENABLE_UPDATER=OFF"
      "-DCMAKE_CXX_SCAN_FOR_MODULES=OFF"
    ];

    installPhase = ''
      runHook preInstall

      linux=../docs/linux
      resources="$out/usr/share/nhl24pc"
      install -Dm755 nhl24 "$out/usr/bin/nhl24"
      install -Dm644 "$linux/nhl24-linux.py" "$linux/nhl24-launcher.py" \
        "$linux/LINUX.md" "$linux/LINUX_RU.md" -t "$out/usr/lib/nhl24pc"
      sed -n 's/^#define NHLPORT_VERSION "\(.*\)"/\1/p' \
        ../src/common/port_version.h > "$out/usr/lib/nhl24pc/VERSION"
      install -Dm644 ../release/user/config.json "$resources/config_default.json"
      install -Dm644 ../release/user/input_config/{default,global}.ini -t "$resources/input_config"
      install -Dm644 ../game_patches/nhl24.xml "$resources/nhl24.xml"
      install -Dm644 ../src/resources/nhl24.png "$resources/nhl24-pc.png"
      install -Dm644 "$resources/nhl24-pc.png" "$out/share/icons/hicolor/256x256/apps/nhl24-pc.png"
      install -Dm644 "$linux/appimage/io.github.hajdeo.nhl24pc.desktop" \
        "$out/share/applications/io.github.hajdeo.nhl24pc.desktop"

      install -Dm755 "$linux/appimage/AppRun" "$out/libexec/nhl24-pc"
      substituteInPlace "$out/libexec/nhl24-pc" \
        --replace-fail 'python=$APPDIR/usr/bin/python3' 'python=${python}/bin/python3' \
        --replace-fail 'cp "$source_file" "$target_file"' 'install -m644 "$source_file" "$target_file"'
      # Nix supplies Python/Tk and the runtime libraries for the native executable.
      sed -i -e '/^export \(PYTHONHOME\|TCL_LIBRARY\|TK_LIBRARY\|LD_LIBRARY_PATH\)=/d' \
        "$out/libexec/nhl24-pc"
      patchShebangs "$out/libexec/nhl24-pc"

      wrapProgram "$out/usr/bin/nhl24" \
        --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [
          pkgs.vulkan-loader
          pkgs.libpulseaudio
          pkgs.pipewire
        ]}"
      makeWrapper "$out/libexec/nhl24-pc" "$out/bin/nhl24-pc" \
        --set APPDIR "$out" \
        --prefix PATH : "${pkgs.lib.makeBinPath [ pkgs.coreutils pkgs.xdg-utils ]}"

      runHook postInstall
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      export NHL24_DATA_ROOT="$TMPDIR/nhl24-check"
      "$out/bin/nhl24-pc" --appimage-smoke-test
      printf '%s\n' keep-me > "$NHL24_DATA_ROOT/user/config.json"
      "$out/bin/nhl24-pc" --appimage-smoke-test
      test "$(cat "$NHL24_DATA_ROOT/user/config.json")" = keep-me
      runHook postInstallCheck
    '';

    meta = {
      description = "Native Linux runtime for the PS4 edition of EA Sports NHL 24";
      homepage = "https://github.com/HajDEO/nhl24pc";
      license = pkgs.lib.licenses.gpl2Plus;
      mainProgram = "nhl24-pc";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  environment.systemPackages = [ nhl24 ];
}
