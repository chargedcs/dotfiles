return {
    'nvim-treesitter/nvim-treesitter',
    build = ":TSUpdate",
    config = function()
	local configs = require("nvim-treesitter.configs")
	configs.setup({
	    highlight = {
		enable = true,
	    },
	    indent = {enable = true},
	    autotag = {enable = true},
	    ensure_installed = {
		"lua",
		"python",
		"html",
		"javascript",
		"css",
	    },
	    auto_install = false,
	})

    end,

    "windwp/nvim-ts-autotag",
    event = "InsertEnter",
    dependencies = "nvim-treesitter/nvim-treesitter",
    config = function()
	require("nvim-ts-autotag").setup()
    end
}
