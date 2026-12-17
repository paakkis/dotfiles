---@type Settings
local settings = require("settings")
---@type Colors
local colors = require("colors")

local cal = sbar.add("item", "calendar", {
	position = "center",
	icon = { drawing = false },
	label = {
		string = os.date("%d/%m/%Y - %H:%M:%S"),
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		color = colors.white,
		padding_left = 0,
		padding_right = 0,
	},
	update_freq = 1,
})

cal:subscribe({ "forced", "routine" }, function(_)
	cal:set({ label = { string = os.date("%d/%m/%Y - %H:%M:%S") } })
end)
