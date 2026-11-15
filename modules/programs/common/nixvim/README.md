# Nixvim Configuration
This is my configuration for Nixvim. I use Neovide as a GUI client, its configuration is also in this repository.

## What is Nixvim?
Nixvim is a Neovim distribution that allows me to configure my Neovim declaratively in Nix. I combine this with home manager to integrate my whole setup together.
![Neovim Scrot](../../../../assets/screenshots/surge_23-02-2026.png)
Above, a nice screenshot of me pretending to work.

## Configuration Style
This configuration is meant to be a translation of my old setup in lua. My old configuration was trying to mimic Doom Emacs, and that style remains here. LazyVim is also a Neovim distribution that I enjoyed using before this, which is why a lot of inspiration comes from there as well.

## Claude Code with GPT models

The `plugins/claudecode.nix` module enables coder/claudecode.nvim with a Snacks terminal and diff review. The shared `modules/system/claude.nix` module supplies the CLI executable, account credential helper, and four model choices, so Desktop, CLI, and Neovim share one configuration.

Start with `:ClaudeCode` or **Space a c**; choose a model with **Space a m**. Send a visual selection with **Space a s**, add the current buffer with **Space a b**, and accept/reject a proposed diff with **Space a a** / **Space a d**. In the terminal, `/model fable`, `opus`, `sonnet`, and `haiku` select Astra, Sol, Terra, and Luna respectively. The default is Sol.

## Useful Resources
These configs/distros helped me build my own:
* [LazyVim](https://www.lazyvim.org/plugins/ui) - Some nice UI tweaks
* [dc-tec/nixvim](https://github.com/dc-tec/nixvim) - Helped me understand the structure of Nixvim's config
* [khaneliman/khanelivim](https://github.com/khaneliman/khanelivim) - Helped me with syntax for dashboard
