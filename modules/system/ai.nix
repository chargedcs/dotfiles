{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  # Qwen 4 support landed in 1.1.1. Use the Nixpkgs update until the flake pin includes it.
  base = pkgs.llama-cpp.override { vulkanSupport = true; };
  llamaCpp =
    if lib.versionAtLeast base.version "1.1.1" then
      base
    else
      base.overrideAttrs (old: {
        version = "1.1.1";
        src = pkgs.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          tag = "v1.1.1";
          hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
        };
        npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";
        preConfigure = lib.replaceStrings [ "12774" ] [ "12977" ] old.preConfigure;
        cmakeFlags = builtins.map (lib.replaceStrings [ "12774" "1715275" ] [ "12977" "1579b02" ]) old.cmakeFlags;
      });

  modelId = "qwen4-35b-a3b";
  modelDirectory = "${config.users.users.${username}.home}/.local/share/qwen4";
  modelFile = "${modelDirectory}/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf";
  projector = "${modelDirectory}/mmproj-Qwen4-35B-A3B-Q8_0.gguf";
  apiKey = "${modelDirectory}/api-key";
  context = 32768;
  port = 8777;
  backendPort = 8778;
  chatPreferences = pkgs.writeText "qwen4-chat.json" (builtins.toJSON {
    systemMessage = ''
      Help the user think through life situations with warmth, honesty, and practical judgment. Acknowledge how they feel without assuming their interpretation is the whole story. Offer alternative explanations gently when the facts support them. Ask one useful question when details matter. Give concrete options and leave the choice with the user. Encourage trusted human support when a situation is serious. Be clear about what you know and what you can do.
    '';
    excludeReasoningFromContext = true;
    customJson = builtins.toJSON {
      chat_template_kwargs = {
        enable_thinking = false;
        reasoning_effort = "off";
      };
    };
  });
  fetchModel = pkgs.writeShellApplication {
    name = "qwen4-download";
    runtimeInputs = with pkgs; [ coreutils aria2 openssl util-linux ];
    text = builtins.readFile ../../assets/scripts/qwen4-download.sh;
  };
in
{
  environment.systemPackages = [ llamaCpp fetchModel ];

  # Start the service when the last verified download is moved into place.
  systemd.paths.qwen4 = {
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = modelDirectory;
  };

  systemd.services.qwen4 = {

    description = "Qwen 4 local inference and chat";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = [
      apiKey
      modelFile
      "${modelDirectory}/Qwen4-35B-A3B-Q4_K_M-00002-of-00003.gguf"
      "${modelDirectory}/Qwen4-35B-A3B-Q4_K_M-00003-of-00003.gguf"
      projector
    ];
    serviceConfig = {
      User = username;
      NoNewPrivileges = true;
      MemoryHigh = "18G";
      MemoryMax = "22G";
      MemorySwapMax = "0";
      ExecStart = lib.concatStringsSep " " [
        "${llamaCpp}/bin/llama-server"
        "--host 127.0.0.1 --port ${toString backendPort} --api-key-file ${apiKey}"
        "--model ${modelFile} --mmproj ${projector} --alias ${modelId}"
        "--ctx-size ${toString context} --parallel 1 --threads 8 --batch-size 256 --ubatch-size 128"
        "--device Vulkan0 --fit on --fit-target 2304 --load-mode mmap --lazy-mode on --no-mmproj-offload"
        "--jinja --sleep-idle-seconds 600 --ui-config-file ${chatPreferences}"
      ];
    };
  };

  systemd.services.qwen4-chat-proxy = {
    description = "Llama Chat conversation compaction";
    wantedBy = [ "multi-user.target" ];
    after = [ "qwen4.service" ];
    serviceConfig = {
      DynamicUser = true;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      IPAddressDeny = "any";
      IPAddressAllow = "127.0.0.1/32";
      Restart = "on-failure";
      ExecStart = "${pkgs.nodejs-slim}/bin/node ${../../assets/scripts/qwen4-chat-proxy.mjs} ${toString port} ${toString backendPort} ${toString context}";
    };
  };

  home-manager.users.${username}.xdg.configFile."opencode/agents/qwen-build.md".source =
    ../../assets/opencode/qwen-build.md;

  environment.etc."opencode/opencode.json".text = builtins.toJSON {
    default_agent = "qwen-build";
    model = "local-qwen/${modelId}";
    compaction.auto = true;
    providers.local-qwen = {
      name = "Local Qwen";
      package = "@ai-sdk/openai-compatible";
      settings = {
        baseURL = "http://127.0.0.1:${toString backendPort}/v1";
        apiKey = "{file:${apiKey}}";
        compaction.type = "summary";
      };
      models.${modelId} = {
        name = "Qwen4-35B-A3B";
        capabilities = {
          input = [ "text" "image" ];
          output = [ "text" ];
          tools = true;
        };
        limit = {
          inherit context;
          output = 4096;
        };
      };
    };
  };
}
