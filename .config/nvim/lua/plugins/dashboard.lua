return {
    {
	'nvimdev/dashboard-nvim',
	event = 'VimEnter',
	config = function()
	    require('dashboard').setup {
		-- config
		theme = 'doom',
		config = {
		    header = {"eVim"},
		    center = {
			{
			    icon = ' ',
			    icon_hl = 'Title',
			    desc = 'Find File           ',
			    desc_hl = 'String',
			    key = 'f',
			    keymap = 'SPC',
			    key_hl = 'Number',
			    key_format = ' %s', -- remove default surrounding `[]`
			    action = 'lua print(2)'
			},
			{
			    icon = ' ',
			    desc = 'Nvim config',
			    key = 'n c',
			    keymap = 'SPC',
			    key_format = ' %s', -- remove default surrounding `[]`
			    action = 'lua print(3)'
			},
		    },
		    footer = {"Do I go back to Emacs?"}  --your footer
		}

	    }
	end,
	dependencies = { {'nvim-tree/nvim-web-devicons'}}
    },
}
