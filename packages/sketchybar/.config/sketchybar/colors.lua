---@class Colors
---@field black number
---@field white number
---@field red number
---@field green number
---@field blue number
---@field yellow number
---@field orange number
---@field magenta number
---@field grey number
---@field transparent number
---@field bar { bg: number, border: number }
---@field popup { bg: number, border: number }
---@field bg1 number
---@field bg2 number
---@field with_alpha fun(color: number, alpha: number): number

---@type Colors
return {
	default = 0x80ffffff,
	black = 0xff181819,
	white = 0xffe2e2e3,
	red = 0xfff48ba8,
	red_bright = 0xe0f38ba8,
	green = 0xffa7e3a1,
	blue = 0xff89b5fa,
	blue_bright = 0xe089b4fa,
	yellow = 0xffe7c664,
	orange = 0xfff39660,
	magenta = 0xffcba5f7,
	grey = 0xff7f8490,
	transparent = 0x00000000,

	bar = {
		bg = 0xf02c2e34,
		border = 0xff2c2e34,
	},

	popup = {
		bg = 0xc02c2e34,
		border = 0xff7f8490,
	},

	bg1 = 0xff454759,
	bg2 = 0xff585B70,

	accent = 0xFFb482c2,
	accent_bright = 0x33efc2fc,

	spotify_green = 0xe040a02b,

	with_alpha = function(color, alpha)
		if alpha > 1.0 or alpha < 0.0 then
			return color
		end
		return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
	end,
}
