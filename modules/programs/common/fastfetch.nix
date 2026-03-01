{ config, pkgs, nixDotsDirectory, ... }:

{
    programs.fastfetch = {
        enable = true;

        settings = {
            logo = {
                # type = "";
                source = "none";
                color = {
                    "1" = "#bd93f9";
                    "2" = "#bd93f9";
                };
            };

            display = {
                separator = " ";
            };

            modules = [
                "title"
                {
                    type = "cpu";
                    key = "​";
                    color = "#bd93f9";
                    format = "──────────────────────────";
                }
                {
                    type = "os";
                    key = "";
                    keyColor = "#bd93f9";
                }
                {
                    type = "kernel";
                    key = "";
                    keyColor = "#bd93f9";
                }
                {
                    type = "packages";
                    key = "";
                    keyColor = "#bd93f9";
                }
                {
                    type = "shell";
                    key = "";
                    keyColor = "#bd93f9";
                }
                {
                    type = "wm";
                    key = "";
                    keyColor = "#bd93f9";
                }
                {
                    type = "cpu";
                    key = "";
                    keyColor = "#bd93f9";
                    format = "{name} ({cores-physical}C/{cores-logical}T)";
                }
                {
                    type = "gpu";
                    key = "";
                    keyColor = "#bd93f9";
                }
            ];
        };
    };
}

