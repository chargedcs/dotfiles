{ pkgs, lib, ... }:

let
  releases = builtins.fromJSON (builtins.readFile ./minecraft-releases.json);

  appImage =
    pname:
    {
      icon,
      iconSize,
      profile,
      extraPkgs ? _: [ ],
    }:
    let
      release = releases.${pname};
      version = lib.removePrefix "launcher@" (lib.removePrefix "v" release.tag);
      src = pkgs.fetchurl {
        url = "https://github.com/${release.repo}/releases/download/${release.tag}/${release.asset}";
        inherit (release) sha256;
      };
    in
    pkgs.appimageTools.wrapType2 (args: {
      inherit
        pname
        version
        src
        profile
        extraPkgs
        ;
      extraInstallCommands = ''
        install -Dm644 "${args.contents}/${pname}.desktop" "$out/share/applications/${pname}.desktop"
        install -Dm644 "${args.contents}/${icon}.png" "$out/share/icons/hicolor/${iconSize}/apps/${icon}.png"
      '';
      meta.mainProgram = pname;
    });
in
{
  environment.systemPackages = [
            #(appImage "horizon-launcher" {
            #icon = "horizon";
            #iconSize = "512x512";
            #profile = ''
            #export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
            #export HORIZON_LAUNCHER_DESKTOP_EXEC=horizon-launcher
            #'';
            #extraPkgs = pkgs: [
            #pkgs.gamemode
            #pkgs.procps
        #];
        #})
    (appImage "cinnabar" {
      icon = "cinnabar";
      iconSize = "256x256";
      profile = "export CINNABAR_UPDATE_CHECK=0";
    })
  ];
}
