require('config.options')
require('config.keybinds')
require('config.lazy')

if vim.g.neovide then
    vim.o.guifont = "JetBrainsMonoNL Nerd Font Propo:h12"
    vim.g.neovide_theme = 'doom-one'
end
