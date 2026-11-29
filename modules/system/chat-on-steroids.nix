{ pkgs, lib, ... }:

let
  pname = "chat-on-steroids";
  pin = (builtins.fromJSON (builtins.readFile ./chat-on-steroids-release.json)).${pname};
  desktopItem = pkgs.makeDesktopItem {
    name = pname;
    desktopName = "Chat On Steroids";
    exec = pname;
    icon = pname;
    categories = [ "Development" ];
  };
  package = pkgs.appimageTools.wrapType2 (args: {
    inherit pname;
    version = lib.removePrefix "v" pin.tag;
    src = pkgs.fetchurl {
      url = "https://github.com/${pin.repo}/releases/download/${pin.tag}/${pin.asset}";
      inherit (pin) sha256;
    };
    # Nix owns the binary. Without APPIMAGE, CoS cannot stage a replacement.
    profile = "unset APPIMAGE";
    extraPkgs = pkgs: [ pkgs.alsa-lib ];
    extraInstallCommands = ''
      mkdir -p "$out/share/applications"
      cp "${desktopItem}/share/applications/${pname}.desktop" "$out/share/applications/"
      install -Dm644 "${args.contents}/resources/runtime-icon.png" "$out/share/pixmaps/${pname}.png"
    '';
    meta = {
      mainProgram = pname;
      homepage = "https://github.com/totec448-spec/chat-on-steroids";
      license = lib.licenses.mit;
      platforms = [ "x86_64-linux" ];
    };
  });
in
{
  environment.systemPackages = [ package ];
}
