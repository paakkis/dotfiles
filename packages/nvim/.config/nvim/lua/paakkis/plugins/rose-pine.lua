return {
	{
		"rose-pine/neovim",
		name = "rose-pine",
		config = function()
			require('rose-pine').setup({
				variant = 'moon',
				styles = { transparency = true, italic = false },
				palette = {
					moon = {
						base = '#252525', surface = '#303030', overlay = '#424242',
						muted = '#85827d', subtle = '#aca89f', text = '#cdbb92',
						love = '#e06b66', gold = '#c99860', rose = '#e4d8b8',
						pine = '#70afc1', foam = '#78f5ca', iris = '#91ed9c',
						highlight_low = '#2c2c2c', highlight_med = '#414141', highlight_high = '#57474a',
					},
				},
				highlight_groups = {
					Keyword = { fg = '#e1dfd9' }, Statement = { fg = '#e1dfd9' },
					Operator = { fg = 'text' }, Identifier = { fg = 'text' },
					Function = { fg = '#aaa79e' }, Type = { fg = 'iris' },
					String = { fg = 'foam' }, Constant = { fg = 'foam' },
					['@variable'] = { fg = 'text' }, ['@variable.member'] = { fg = 'text' },
					['@keyword'] = { fg = '#e1dfd9' }, ['@type.builtin'] = { fg = 'iris' },
					['@keyword.return'] = { fg = '#e1dfd9' }, ['@keyword.conditional'] = { fg = '#e1dfd9' },
					['@type'] = { fg = 'iris' }, ['@boolean'] = { fg = 'foam' },
					['@constant.builtin'] = { fg = 'foam' }, ['@function'] = { fg = '#aaa79e' },
					['@function.call'] = { fg = '#aaa79e' }, ['@string'] = { fg = 'foam' },
					['@punctuation'] = { fg = 'text' },
					LineNr = { fg = 'muted' }, CursorLineNr = { fg = 'iris' },
					WinSeparator = { fg = '#575757' },
					StatusLine = { fg = 'text', bg = 'NONE' },
					EmberAccent = { fg = 'iris', bg = 'NONE' },
					EmberBadge = { fg = 'base', bg = 'iris' },
				},
			})

			vim.cmd("colorscheme rose-pine")

		end
	},
}
