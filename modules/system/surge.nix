{ pkgs, username, hostname, inputs, lib, ... }:

let
    sdcpp = (pkgs.stable-diffusion-cpp.override { rocmSupport = true; }).overrideAttrs (old: {
        src = pkgs.fetchFromGitHub {
            owner = "leejet";
            repo = "stable-diffusion.cpp";
            rev = "2988060a4338a5dcd94721c964a8e87003c1ac8b";
            fetchSubmodules = true;
            hash = "sha256-uzc4z2TxHyC1dJmMvJJDEywCV8zXcNdWa8UYFWryDpg=";
        };
    });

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
    boot = { 
        loader = {
            timeout = 3; # 3 second wait time

            # secure boot
            systemd-boot.enable = lib.mkForce false;
        };

        # secure boot
        lanzaboote = {
            enable = true;
            pkiBundle = "/var/lib/sbctl";
        };

        supportedFilesystems = [ "ntfs" ]; # NTFS support 
    };

    programs.hyprland.enable = false; # hyprland for surge
    programs.dux-shell.enable = true; # dank material shell for niri | the configuration for it isn't in this repo since I basically use the defaults
    programs.xwayland.enable = true; # idk bro

    # for winboat
    virtualisation.docker.enable = true;
    users.users.${username}.extraGroups = ["docker"];

    services.hardware.openrgb.enable = true; # fan RGB colours
    networking.networkmanager.wifi.powersave = false; # stop powersaving on wifi
    # hardware.openrazer.enable = true; # razer mouse

    # improve Steam game performance
    programs.gamemode.enable = true;

    # virt-manager
    programs.virt-manager.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    virtualisation.libvirtd = {
        enable = true;

        qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = true;
            swtpm.enable = true;
        };
    }; 

    # filetransfer
    services.usbmuxd.enable = true;

    # games [NONFREE]
    programs.steam.enable = true;

    # Graphics settings
    hardware.graphics = {
        enable = true; # graphics acceleration
        enable32Bit = true; # needed for Steam
    };

    # Functionality with packages to make my keyboard software work:
    services.udev.packages = with pkgs; [
        qmk
        qmk-udev-rules
        qmk_hid
        via
        vial
    ];

    # surge specific
    environment.systemPackages = with pkgs; [
        # Razer:
        openrazer-daemon # backend daemon
        polychromatic # frontend application

        # AI
        opencode # coding harness
        amdgpu_top # monitor GPU while running AI
        sdcpp # stable-diffusion.cpp (ROCm, recent upstream)

        # Misc
        sddm-astronaut # SDDM theme
        gamescope # compositor
        krita # painting
        sbctl # secure boot control
    ];

    # local AI
    services.ollama = {
        enable = true;
        package = pkgs.ollama-rocm;
        # rocmOverrideGfx = "11.0.0";
        environmentVariables = {
            OLLAMA_FLASH_ATTENTION = "1";
            OLLAMA_KV_CACHE_TYPE = "q8_0";
            OLLAMA_CONTEXT_LENGTH = "30720"; # 30k token context limit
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

    # open-webui 0.12.3 needs mcp 1.x (mcp 2.x dropped streamablehttp_client)
    nixpkgs.overlays = [
        (final: prev: {
            pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
                (pyfinal: pyprev: {
                    # standalone mcp 1.x (nixpkgs' 2.x is split into mcp + mcp-types, so overriding it breaks)
                    mcp = pyfinal.buildPythonPackage rec {
                        pname = "mcp";
                        version = "1.30.0";
                        pyproject = true;

                        src = prev.fetchFromGitHub {
                            owner = "modelcontextprotocol";
                            repo = "python-sdk";
                            tag = "v${version}";
                            hash = "sha256-EkmTqsK+vBJcURuwFkhtNJMFgtzgw/7Cd+Fpav4P/ko="; # rebuild once, paste the real hash from the error
                        };

                        env.UV_DYNAMIC_VERSIONING_BYPASS = version;

                        build-system = with pyfinal; [ hatchling uv-dynamic-versioning ];
                        dependencies = with pyfinal; [
                            anyio httpx httpx-sse jsonschema pydantic pydantic-settings
                            pyjwt cryptography python-multipart sse-starlette starlette
                            typing-extensions typing-inspection uvicorn
                        ];

                        doCheck = false;
                        pythonImportsCheck = [ "mcp" ];
                    };
                })
            ];
        })
    ];

    # accessing it
    services.open-webui = {
        enable = true;

        package = pkgs.open-webui.overrideAttrs (old: {
            makeWrapperArgs = lib.concatMap (lib.splitString " ") (old.makeWrapperArgs or []);
        });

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
            ENABLE_TAGS_GENERATION = "False";
            ENABLE_FOLLOW_UP_GENERATION = "False";
            ENABLE_AUTOCOMPLETE_GENERATION = "False";
        };
    };

    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8080 ];
}
