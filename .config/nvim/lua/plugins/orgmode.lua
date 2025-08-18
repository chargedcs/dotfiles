return {
    {
	'nvim-orgmode/orgmode',
	event = 'VeryLazy',
	ft = { 'org' },
	config = function()
	    -- Setup orgmode
	    require('orgmode').setup({
		org_agenda_files = '~/.extra/*',
		org_default_notes_file = '~/.extra/org.org',
		org_startup_folded = 'showeverything',
	    })

	end,
    }
}
