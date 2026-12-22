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
    home.packages = [
        agyUpdateAll
        pkgs.grim
    ];

    # Declarative, secret-free plugin wrappers synced across Surge and Volt.
    # Writable upstream plugins (agy-fast, ponytail, humanizer, niri-computer-use binary/skill)
    # are bootstrapped and updated by agy-update-all.
    home.file = {
        ".gemini/config/plugins/token-hygiene/plugin.json" = {
            source = ../../../assets/agy/token-hygiene/plugin.json;
            force = true;
        };
        ".gemini/config/plugins/token-hygiene/hooks.json" = {
            source = ../../../assets/agy/token-hygiene/hooks.json;
            force = true;
        };
        ".gemini/config/plugins/token-hygiene/rules/AGENTS.md" = {
            source = ../../../assets/agy/token-hygiene/rules/AGENTS.md;
            force = true;
        };
        ".gemini/config/plugins/token-hygiene/scripts/context-guard.mjs" = {
            source = ../../../assets/agy/token-hygiene/scripts/context-guard.mjs;
            force = true;
        };
        ".gemini/config/plugins/niri-computer-use/plugin.json" = {
            source = ../../../assets/agy/niri-computer-use/plugin.json;
            force = true;
        };
        ".gemini/config/plugins/niri-computer-use/mcp_config.json" = {
            source = ../../../assets/agy/niri-computer-use/mcp_config.json;
            force = true;
        };
        ".gemini/config/plugins/niri-computer-use/rules/AGENTS.md" = {
            source = ../../../assets/agy/niri-computer-use/rules/AGENTS.md;
            force = true;
        };
        ".config/niri-computer-use/policy.toml" = {
            source = ../../../assets/agy/niri-computer-use/policy.toml;
            force = true;
        };
    };

    systemd.user.services.agy-update-all = {
        Unit = {
            Description = "Bootstrap and update Antigravity plugins, skills, and local helper tools";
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
