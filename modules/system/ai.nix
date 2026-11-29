{ pkgs, ... }:

let
    sdcpp = pkgs.stable-diffusion-cpp.override { rocmSupport = true; };

    qwenImage = {
        model = pkgs.fetchurl {
            url = "https://huggingface.co/unsloth/Qwen-Image-2.1-GGUF/resolve/main/qwen-image-2.1-Q4_K_M.gguf";
            hash = "sha256-Yx1TLnynHo2QqHxx02mXYagSA50i4zcOh0mNh3VGYP4=";
        };
        vae = pkgs.fetchurl {
            url = "https://huggingface.co/unsloth/Qwen-Image-2.1-FP8/resolve/main/vae/qwen_image_2.1_vae_bf16.safetensors";
            hash = "sha256-cYef/VMh5tEMPIdRPitHSxJS76fz3sKWkhSpvwam3Vw=";
        };
        llm = pkgs.fetchurl {
            url = "https://huggingface.co/unsloth/Qwen3-VL-8B-Instruct-GGUF/resolve/main/Qwen3-VL-8B-Instruct-UD-Q4_K_XL.gguf";
            hash = "sha256-49Gm6Hxcsx4FTyw7wN2C/94FL2E95e7zZlt70zybcD4=";
        };
    };

in
{
    environment.systemPackages = [ sdcpp ];

    # local AI
    services.ollama = {
        enable = true;
        package = pkgs.ollama-rocm;
        loadModels = [ "qwen3.5:9b" "gemma4:e4b" "gemma4:12b" ];
        environmentVariables = {
            OLLAMA_FLASH_ATTENTION = "1";
            OLLAMA_KV_CACHE_TYPE = "q8_0";
            OLLAMA_CONTEXT_LENGTH = "4096";
            LLAMA_ARG_FIT_TARGET = "1536"; # Leave room for the desktop and vision projector.
            OLLAMA_MAX_LOADED_MODELS = "1"; # only run one model at a time
            OLLAMA_KEEP_ALIVE = "2m"; # turn off the model after 2 minutes
        };
    };

    systemd.sockets.sd-proxy = {
        wantedBy = [ "sockets.target" ];
        listenStreams = [ "127.0.0.1:1234" ]; # Open WebUI keeps using this port
    };

    systemd.services.sd-proxy = {
        requires = [ "sd-server.service" ];
        after = [ "sd-server.service" ];
        serviceConfig = {
            ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd --exit-idle-time=2min 127.0.0.1:1235";
            PrivateTmp = true;
        };
    };

    systemd.services.sd-server = {
        description = "Qwen-Image 2.1 (sd.cpp OpenAI-compatible server)";
        unitConfig.StopWhenUnneeded = true; # stops when the proxy exits
        environment.HIP_VISIBLE_DEVICES = "0";
        serviceConfig = {
            DynamicUser = true;
            SupplementaryGroups = [ "video" "render" ];
            ExecStart = ''
                ${sdcpp}/bin/sd-server \
                --listen-ip 127.0.0.1 --listen-port 1235 \
                --diffusion-model ${qwenImage.model} \
                --vae ${qwenImage.vae} \
                --llm ${qwenImage.llm} \
                --diffusion-fa --offload-to-cpu
            '';
            # wait until the server is actually listening before the proxy forwards
            ExecStartPost = "${pkgs.bash}/bin/bash -c 'until (echo > /dev/tcp/127.0.0.1/1235) 2>/dev/null; do sleep 0.5; done'";
        };
    };

    services.open-webui = {
        enable = true;

        host = "0.0.0.0";
        port = 8080;

        environment = {
            OLLAMA_BASE_URL = "http://127.0.0.1:11434";

            # image generation through sd-server
            ENABLE_IMAGE_GENERATION = "True";
            IMAGE_GENERATION_ENGINE = "openai";
            IMAGES_OPENAI_API_BASE_URL = "http://127.0.0.1:1234/v1";
            IMAGES_OPENAI_API_KEY = "none";
            IMAGE_SIZE = "1024x1024";
            ENABLE_PERSISTENT_CONFIG = "False"; # Nix config always wins over UI-saved settings
            # Require explicit model opt-in for tools that can schedule work.
            DEFAULT_MODEL_METADATA = builtins.toJSON {
                builtinTools = {
                    automations = false;
                    calendar = false;
                };
            };
            ENABLE_TAGS_GENERATION = "False";
            ENABLE_FOLLOW_UP_GENERATION = "False";
            ENABLE_AUTOCOMPLETE_GENERATION = "False";
        };
    };

    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8080 ];
}
