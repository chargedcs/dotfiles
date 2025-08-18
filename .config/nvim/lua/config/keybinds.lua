-- Leader
vim.g.mapleader = " "
-- cd
vim.keymap.set("n", "<leader>.", vim.cmd.Dired)
-- cfg
vim.keymap.set("n", "<leader>nc", ":Dired /home/sougato/.config/nvim/<CR>")
-- bi
vim.keymap.set("n", "<leader>bi", ":Telescope buffers<CR>")
-- neotree
vim.keymap.set("n", "<leader>nt", vim.cmd.Neotree)
-- split
vim.keymap.set("n", "<leader>sr", vim.cmd.vsp) -- split right
vim.keymap.set("n", "<leader>sb", vim.cmd.sp) -- split below

