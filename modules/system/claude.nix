{ pkgs, lib, inputs, username, ... }:

let
    home = "/home/${username}";
    desktop = inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default;
    proxy = pkgs.cliproxyapi;

    # Current model versions, verified against the ChatGPT account on 2026-11-15.
    # Keep aliases stable when updating the upstream model IDs.
    models = [
        { tier = "opus"; model = "gpt-6.2-sol"; label = "GPT-6.2 Sol"; aliases = [ "claude-opus" "opus" "claude-opus-4-8" ]; }
        { tier = "fable"; model = "gpt-6.2-astra"; label = "GPT-6.2 Astra"; aliases = [ "claude-fable" "fable" ]; }
        { tier = "sonnet"; model = "gpt-6.1-terra"; label = "GPT-6.1 Terra"; aliases = [ "claude-sonnet" "sonnet" "claude-sonnet-5" "claude-sonnet-4-5" ]; }
        { tier = "haiku"; model = "gpt-6-luna"; label = "GPT-6 Luna"; aliases = [ "claude-haiku" "haiku" "claude-haiku-4-5" ]; }
    ];

    proxyTemplate = pkgs.writeText "cliproxyapi-template.json" (builtins.toJSON {
        config-version = 8;
        server = { host = "127.0.0.1"; port = 8317; };
        access.api-keys = [];
        oauth = {
            model-alias.codex = lib.concatMap (entry: map (alias: {
                name = entry.model;
                inherit alias;
                fork = true;
                display-name = "${entry.label} (ChatGPT Plus)";
            }) entry.aliases) models;
        };
        management = { allow-remote = false; secret-key = ""; disable-control-panel = true; };
        client.claude.show-codex-commentary = true;
        multimedia.disable-image-generation = "passthrough";
    });

    setup = pkgs.writeShellApplication {
        name = "claude-gpt-setup";
        runtimeInputs = with pkgs; [ coreutils jq openssl ];
        text = builtins.readFile ../../assets/scripts/claude-gpt-setup.sh;
    };

    credentialHelper = pkgs.writeShellApplication {
        name = "claude-gpt-key";
        runtimeInputs = [ pkgs.coreutils ];
        text = ''
            key="''${XDG_DATA_HOME:-$HOME/.local/share}/cliproxyapi/client-key"
            if [[ ! -s "$key" ]]; then
                echo "Start cliproxyapi.service to create the local gateway key." >&2
                exit 1
            fi
            cat "$key"
        '';
    };

    desktopSettings = {
        deploymentMode = "3p";
        inferenceProvider = "gateway";
        inferenceCredentialKind = "helper-script";
        inferenceGatewayBaseUrl = "http://127.0.0.1:8317";
        inferenceGatewayAuthScheme = "bearer";
        inferenceCredentialHelper = "${credentialHelper}/bin/claude-gpt-key";
        modelDiscoveryEnabled = false;
        inferenceModels = map (entry: {
            name = builtins.head entry.aliases;
            labelOverride = "${entry.label} · ${entry.tier}";
            anthropicFamilyTier = entry.tier;
            isFamilyDefault = true;
        }) models;
        # GPT does not implement Anthropic's Auto-mode classifier contract.
        autoModeEnabled = false;
        disableAutoUpdates = true; # Nix owns application updates.
    };

    gatewayReady = pkgs.writeShellApplication {
        name = "claude-gpt-ready";
        runtimeInputs = with pkgs; [ systemd curl coreutils jq credentialHelper ];
        text = ''
            systemctl --user start cliproxyapi.service
            key=$(claude-gpt-key)
            for _ in {1..50}; do
                # Pass the private key over stdin, not in curl's process arguments.
                catalog=$(printf 'header = "x-api-key: %s"\n' "$key" | curl --config - --silent --max-time 1 http://127.0.0.1:8317/v1/models || true)
                if jq --argjson required '${builtins.toJSON (map (entry: builtins.head entry.aliases) models)}' -e '
                    [.data[]?.id] as $available
                    | all($required[]; . as $id | $available | index($id) != null)
                ' <<< "$catalog" >/dev/null 2>&1; then
                    unset key catalog
                    exit 0
                fi
                sleep 0.2
            done
            echo "GPT routes are not ready. Sign in with claude-gpt-login, or check: journalctl --user -u cliproxyapi" >&2
            exit 1
        '';
    };

    desktopLauncher = pkgs.writeShellApplication {
        name = "claude-desktop-gpt";
        text = ''
            ${gatewayReady}/bin/claude-gpt-ready
            exec ${desktop}/bin/claude-desktop "$@"
        '';
    };

    cliEnvironment = {
        ANTHROPIC_BASE_URL = "http://127.0.0.1:8317";
        # Versionless gateway routes use a conservative window for every GPT model.
        CLAUDE_CODE_MAX_CONTEXT_TOKENS = "200000";
    } // builtins.listToAttrs (lib.concatMap (entry:
        let prefix = "ANTHROPIC_DEFAULT_${lib.toUpper entry.tier}_MODEL";
        in [
            { name = prefix; value = builtins.head entry.aliases; }
            { name = "${prefix}_NAME"; value = "${entry.label} · ${entry.tier}"; }
            { name = "${prefix}_DESCRIPTION"; value = "${entry.model} through your local ChatGPT gateway"; }
        ]
    ) models);

    cliSettings = pkgs.writeText "claude-gpt-cli-settings.json" (builtins.toJSON {
        apiKeyHelper = "${credentialHelper}/bin/claude-gpt-key";
        model = (builtins.head models).tier;
        env = cliEnvironment;
    });

    cliLauncher = pkgs.writeShellApplication {
        name = "claude";
        text = ''
            case "''${1:-}" in
                --help|-h|--version|-v) exec ${pkgs.claude-code}/bin/claude "$@" ;;
            esac
            # Use the shared gateway credential even from a previously configured shell.
            # Preserve IDE discovery/connection variables supplied by claudecode.nvim.
            unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN CLAUDE_CODE_OAUTH_TOKEN
            unset CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX CLAUDE_CODE_USE_FOUNDRY
            ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "export ${name}=${lib.escapeShellArg value}") cliEnvironment)}
            ${gatewayReady}/bin/claude-gpt-ready
            exec ${pkgs.claude-code}/bin/claude --settings ${cliSettings} "$@"
        '';
    };

    login = pkgs.writeShellApplication {
        name = "claude-gpt-login";
        text = ''
            ${setup}/bin/claude-gpt-setup ${proxyTemplate}
            exec ${proxy}/bin/cliproxyapi -config "${home}/.config/cliproxyapi/config.yaml" -codex-device-login "$@"
        '';
    };
in
{
    # Desktop reads this supported machine policy automatically: no repeated imports.
    # It contains only model routes and a helper path, never the key or OAuth tokens.
    environment.etc."claude-desktop/managed-settings.json" = {
        text = builtins.toJSON desktopSettings;
        # Desktop opens this policy with O_NOFOLLOW: NixOS's default symlink is rejected.
        mode = "0644";
        uid = 0;
        gid = 0;
    };

    home-manager.users.${username} = { config, ... }: {
        home.packages = [ desktop proxy desktopLauncher cliLauncher login ];
        xdg.configFile."cliproxyapi/cli-settings.json".source = cliSettings;

        # Nixvim must execute the gateway wrapper, including its IDE environment.
        programs.nixvim = {
            dependencies.claude-code.package = cliLauncher;
            plugins.claudecode.package = pkgs.vimPlugins.claudecode-nvim;
            plugins.claudecode.settings = {
                terminal_cmd = "${cliLauncher}/bin/claude";
                models = map (entry: {
                    name = "${entry.label} · ${entry.tier}";
                    value = entry.tier;
                }) models;
            };
        };
        xdg.configFile."cliproxyapi/desktop-settings.json".text = builtins.toJSON desktopSettings;

        # Replace the enable-link from the initial imperative setup.
        xdg.configFile."systemd/user/default.target.wants/cliproxyapi.service".force = true;

        systemd.user.services.cliproxyapi = {
            Unit = {
                Description = "Local ChatGPT gateway for Claude clients";
                After = [ "network-online.target" ];
                Wants = [ "network-online.target" ];
            };
            Service = {
                Type = "simple";
                Environment = [ "XDG_CONFIG_HOME=${config.xdg.configHome}" "XDG_DATA_HOME=${config.xdg.dataHome}" ];
                ExecStartPre = "${setup}/bin/claude-gpt-setup ${proxyTemplate}";
                ExecStart = "${proxy}/bin/cliproxyapi -config ${config.xdg.configHome}/cliproxyapi/config.yaml";
                WorkingDirectory = "${config.home.homeDirectory}";
                Restart = "on-failure";
                RestartSec = 5;
                UMask = "0077";
            };
            Install.WantedBy = [ "default.target" ];
        };

        # Shadow the upstream desktop entry so app-menu launches also start the proxy.
        xdg.desktopEntries."com.anthropic.Claude" = {
            name = "Claude (ChatGPT)";
            comment = "Claude Desktop with your ChatGPT models";
            exec = "${desktopLauncher}/bin/claude-desktop-gpt %U";
            icon = "claude-desktop";
            terminal = false;
            categories = [ "Development" "Utility" ];
            mimeType = [ "x-scheme-handler/claude" "application/vnd.anthropic.mcpb" "application/vnd.anthropic.skill" ];
            settings.StartupWMClass = "com.anthropic.Claude";
        };
    };
}
