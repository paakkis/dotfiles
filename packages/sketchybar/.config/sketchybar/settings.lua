---@class Settings
---@field paddings number
---@field group_paddings number
---@field icons string
---@field font { text: string, numbers: string, icons: string, style_map: table<string, string> }

---@type Settings
return {
	paddings = 3,
	group_paddings = 5,

	-- icons = "sf-symbols",
	icons = "NerdFont",

	-- This is a font configuration for SF Pro and SF Mono (installed manually)
	-- font = require("helpers.default_font"),

	-- Match the Ember iTerm2 profile. Fantasque has Regular and Bold weights.
	font = {
		icons = "JetBrainsMono Nerd Font",
		text = "FantasqueSansM Nerd Font Mono",
		numbers = "FantasqueSansM Nerd Font Mono",
		style_map = {
			["Regular"] = "Regular",
			["Semibold"] = "Regular",
			["Bold"] = "Bold",
			["Heavy"] = "Bold",
			["Black"] = "Bold",
		},
	},
	padding = {
		icon_item = {
			icon = {
				padding_left = 12,
				padding_right = 12,
			},
		},
		icon_label_item = {
			icon = {
				padding_left = 8,
				padding_right = 0,
			},
			label = {
				padding_left = 6,
				padding_right = 8,
			},
		},
	},
}
