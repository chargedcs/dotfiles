return {
    {
	'nvimdev/dashboard-nvim',
	event = 'VimEnter',
	config = function()
	    require('dashboard').setup {
		-- config
		theme = 'hyper',
		config = {
		    header = {
			' ███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗',
			' ████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║',
			' ██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║',
			' ██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║',
			' ██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║',
			' ╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝',
		    },
		    packages = { enable = true }, -- show how many plugins neovim loaded
		    -- limit how many projects list, action when you press key or enter it will run this action.
		    -- action can be a function type, e.g.
		    -- action = func(path) vim.cmd('Telescope find_files cwd=' .. path) end
		    project = { enable = true, limit = 8, label = '', action = 'Telescope find_files cwd=' },
		    mru = { enable = true, limit = 10, label = '', cwd_only = false },
		    footer = {}, -- footer
		},
	    }
	end,
	dependencies = { {'nvim-tree/nvim-web-devicons'}}
    },
}
