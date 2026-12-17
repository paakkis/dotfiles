---@type Colors
local colors = require("colors")
---@type Settings
local settings = require("settings")

local focused_dot_color   = colors.magenta
local unfocused_dot_color = colors.with_alpha(colors.magenta, 0.45)

-- key codes for 1-9 (native Mission Control desktop shortcuts)
local desktop_keycodes = { 18, 19, 20, 21, 23, 22, 26, 28, 25 }

---@type table<number, SbarItem>
local spaces = {}

local space_window_observer = sbar.add("item", {
	drawing = false,
	updates = true,
})

local setup_spaces = function()
	for index, _ in pairs(spaces) do
		sbar.remove("space." .. index)
	end
	spaces = {}

	sbar.exec("yabai -m query --spaces | grep -E '\"index\"|\"has-focus\"'", function(output)
		local indices = {}
		local focused_index = nil
		local current_index = nil

		for line in output:gmatch("[^\n]+") do
			local index = line:match('"index":%s*(%d+)')
			if index then
				current_index = tonumber(index)
				table.insert(indices, current_index)
			end
			local focused = line:match('"has%-focus":%s*(%a+)')
			if focused == "true" and current_index then
				focused_index = current_index
			end
		end

		for _, index in ipairs(indices) do
			local focused = (index == focused_index)

			local space = sbar.add("item", "space." .. index, {
				icon = {
					string = tostring(index),
					font = {
						family = settings.font.text,
						style = settings.font.style_map[focused and "Bold" or "Regular"],
						size = 13.0,
					},
					color = focused and colors.white or colors.grey,
					padding_left = 7,
					padding_right = 3,
				},
				label = {
					string = focused and "◉" or "●",
					font = { size = 10.0 },
					color = focused and focused_dot_color or unfocused_dot_color,
					padding_left = 0,
					padding_right = 7,
					y_offset = -1,
				},
				background = {
					drawing = true,
					color = focused and colors.bg1 or colors.bar.bg,
					corner_radius = 5,
					height = 22,
				},
				padding_left = 2,
				padding_right = 2,
				-- macOS 27: yabai space --focus is broken (no scripting addition), so press
				-- the native cmd+alt+N "Switch to Desktop N" shortcut instead.
				click_script = desktop_keycodes[index]
					and ("osascript -e 'tell application \"System Events\" to key code "
						.. desktop_keycodes[index] .. " using {command down, option down}'")
					or ("yabai -m space --focus " .. index),
			})

			spaces[index] = space
		end
	end)
end

space_window_observer:subscribe(
	{ "space_change", "display_change", "window_focused", "window_created", "window_destroyed", "window_moved", "system_woke" },
	function(_) setup_spaces() end
)

setup_spaces()
