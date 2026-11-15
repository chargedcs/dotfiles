{
    plugins.claudecode = {
        enable = true;
        settings = {
            focus_after_send = true;
            terminal = {
                provider = "snacks";
                split_side = "right";
            };
            diff_opts = {
                layout = "vertical";
                open_in_new_tab = true;
            };
        };
    };

    # The executable and model picker come from the shared gateway module.
    keymaps = [
        { mode = "n"; key = "<leader>ac"; action = "<cmd>ClaudeCode<CR>"; options.desc = "Toggle Claude / GPT"; }
        { mode = "n"; key = "<leader>af"; action = "<cmd>ClaudeCodeFocus<CR>"; options.desc = "Focus Claude / GPT"; }
        { mode = "n"; key = "<leader>am"; action = "<cmd>ClaudeCodeSelectModel<CR>"; options.desc = "Select GPT model"; }
        { mode = "n"; key = "<leader>ar"; action = "<cmd>ClaudeCode --resume<CR>"; options.desc = "Resume Claude / GPT"; }
        { mode = "n"; key = "<leader>ab"; action = "<cmd>ClaudeCodeAdd %<CR>"; options.desc = "Add current buffer to Claude"; }
        { mode = "v"; key = "<leader>as"; action = "<cmd>ClaudeCodeSend<CR>"; options.desc = "Send selection to Claude"; }
        { mode = "n"; key = "<leader>aa"; action = "<cmd>ClaudeCodeDiffAccept<CR>"; options.desc = "Accept Claude diff"; }
        { mode = "n"; key = "<leader>ad"; action = "<cmd>ClaudeCodeDiffDeny<CR>"; options.desc = "Reject Claude diff"; }
    ];
}
