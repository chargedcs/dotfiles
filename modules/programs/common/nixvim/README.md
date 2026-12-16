# Nixvim configuration

My Neovim configuration, written in Nix and integrated through Home Manager. Its Doom Emacs-style keybindings and UI also take inspiration from LazyVim. The shared [Neovide configuration](../neovide.nix) is retained but currently disabled; Neovim itself is enabled on both hosts.

![Historical Neovim screenshot](../../../../assets/screenshots/surge_23-02-2026.png)

## Where to edit

| File | Purpose |
| --- | --- |
| [default.nix](./default.nix) | Enable Nixvim, import modules, and choose the host theme: Tokyonight on Surge, Gruvbox Material on Volt |
| [options.nix](./options.nix) | Editor options, indentation, line numbers, and NetRW behaviour |
| [keymaps.nix](./keymaps.nix) | Shared shortcuts; the leader key is Space |
| [plugins/](./plugins/) | Completion, language servers, syntax, navigation, UI, and Org mode |
| [plugins/misc.nix](./plugins/misc.nix) | Other enabled plugins, including Neo-tree |
| [plugins/snacks.nix](./plugins/snacks.nix) | Dashboard, scrolling, indentation guides, and notifications |

Only modules in the import list are loaded. The separate `plugins/neotree.nix` file is a placeholder; the active Neo-tree configuration is in `plugins/misc.nix`.

Some shortcuts deliberately replace normal Vim behaviour. In particular, **Ctrl w** force-closes the current buffer instead of opening Vim's window-command prefix; unsaved changes in that buffer can be discarded. See `keymaps.nix` before changing shortcuts.

## Validation

Use the [root validation commands](../../../../README.md#validate-build-and-apply) for both hosts after editing. Those commands check syntax and evaluate the configuration; they do not launch Neovim or test interactive shortcuts.

## Useful resources

- [LazyVim](https://www.lazyvim.org/plugins/ui): UI inspiration.
- [dc-tec/nixvim](https://github.com/dc-tec/nixvim): Nixvim configuration structure.
- [khaneliman/khanelivim](https://github.com/khaneliman/khanelivim): Dashboard syntax.
