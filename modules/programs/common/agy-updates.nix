{ pkgs, ... }:
let
    agyUpdateAll = pkgs.writeShellApplication {
        name = "agy-update-all";
        runtimeInputs = with pkgs; [
            coreutils
            curl
            findutils
            gawk
            git
            gnugrep
            gnutar
            gzip
            libnotify
        ];
        text = builtins.readFile ../../../assets/scripts/agy-update-all.sh;
    };
in
{
    home.packages = [ agyUpdateAll ];

    systemd.user.services.agy-update-all = {
        Unit = {
            Description = "Update Antigravity plugins, skills, and local helper tools";
            After = [ "network-online.target" ];
        };
        Service = {
            Type = "oneshot";
            ExecStart = "${agyUpdateAll}/bin/agy-update-all";
        };
    };

    systemd.user.timers.agy-update-all = {
        Unit.Description = "Daily Antigravity extension and skill updates";
        Timer = {
            OnBootSec = "10m";
            OnUnitActiveSec = "1d";
            RandomizedDelaySec = "30m";
            Persistent = true;
        };
        Install.WantedBy = [ "timers.target" ];
    };
}
