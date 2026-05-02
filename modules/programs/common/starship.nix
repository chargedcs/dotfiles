# converted to nix by gemini
# original configuration from DistroTube @ https://gitlab.com/dwt1/dotfiles/-/blob/master/.config/starship.toml

{ ... }:

{
    programs.starship = {
        enable = true;
        settings = {
            # Character configuration (active)
            character = {
                success_symbol = "[➜](bold green)";
                error_symbol = "[✗](bold red)";
            };

            username = {
                style_user = "green bold";
                style_root = "red bold";
                format = "[$user]($style) ";
                disabled = false;
                show_always = true;
            };

            hostname = {
                ssh_only = false;
                format = "on [$hostname](bold purple) ";
                trim_at = ".";
                disabled = false;
            };

            directory = {
                read_only = " ";
                truncation_length = 10;
                truncate_to_repo = true;
                style = "bold italic blue";
            };

            cmd_duration = {
                min_time = 4;
                show_milliseconds = false;
                disabled = false;
                style = "bold italic red";
            };

            aws.symbol = "  ";
            conda.symbol = " ";
            dart.symbol = " ";
            elixir.symbol = " ";
            elm.symbol = " ";
            golang.symbol = " ";
            java.symbol = " ";
            julia.symbol = " ";
            haskell.symbol = "λ ";
            nim.symbol = " ";
            nix_shell.symbol = " ";
            package.symbol = " ";
            perl.symbol = " ";
            php.symbol = " ";
            ruby.symbol = " ";
            rust.symbol = " ";
            scala.symbol = " ";
            shlvl.symbol = " ";
            swift.symbol = "ﯣ ";
            memory_usage.symbol = " ";

            docker_context = {
                symbol = " ";
                format = "via [$symbol$context]($style) ";
                style = "blue bold";
                only_with_files = true;
                detect_files = [ "docker-compose.yml" "docker-compose.yaml" "Dockerfile" ];
                disabled = false;
            };

            git_branch.symbol = " ";
            hg_branch.symbol = " ";

            git_status = {
                format = "([\\[$all_status$ahead_behind\\]]($style) )";
                stashed = "[\${count}*](green)";
                modified = "[\${count}+](yellow)";
                deleted = "[\${count}-](red)";
                conflicted = "[\${count}~](red)";
                ahead = "⇡\${count}";
                behind = "⇣\${count}";
                untracked = "[\${count}?](blue)";
                staged = "[\${count}+](green)";
            };

            git_state = {
                style = "bold red";
                format = "[$state( $progress_current/$progress_total) ]($style)";
                rebase = "rebase";
                merge = "merge";
                revert = "revert";
                cherry_pick = "cherry";
                bisect = "bisect";
                am = "am";
                am_or_rebase = "am/rebase";
            };

            python = {
                symbol = "🐍 ";
                format = "via [\${symbol}python (\${version} )(\\(\$virtualenv\\) )]($style)";
                style = "bold yellow";
                pyenv_prefix = "venv ";
                python_binary = [ "./venv/bin/python" "python" "python3" "python2" ];
                detect_extensions = [ "py" ];
                version_format = "v\${raw}";
            };

            nodejs = {
                format = "via [ Node.js $version](bold green) ";
                detect_files = [ "package.json" ".node-version" ];
                detect_folders = [ "node_modules" ];
            };
        };
    };
}

