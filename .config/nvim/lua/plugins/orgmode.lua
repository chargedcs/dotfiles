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
    },

    {
	"mrshmllow/orgmode-babel.nvim",
	dependencies = {
	    "nvim-orgmode/orgmode",
	    "nvim-treesitter/nvim-treesitter"
	},
	cmd = { "OrgExecute", "OrgTangle" },
	opts = {
	    -- by default, none are enabled
	    langs = { "python", "lua", "emacs-lisp"},

	    -- paths to emacs packages to additionally load
	    load_paths = {}
	}
    },
}
