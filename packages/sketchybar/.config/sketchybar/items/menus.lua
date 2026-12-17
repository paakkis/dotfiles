---@type Colors
local colors = require("colors")
---@type Settings
local settings = require("settings")
---@type Icons
local icons = require("icons")

local menu_watcher = sbar.add("item", {
	drawing = false,
	updates = false,
})
local space_menu_swap = sbar.add("item", {
	drawing = false,
	updates = true,
})
sbar.add("event", "swap_menus_and_spaces")

local toggle_btn = sbar.add("item", "section.toggle", {
	updates = true,
	padding_left = 2,
	padding_right = 2,
	icon = {
		string = icons.switch.on,
		font = {
			family = settings.font.icons,
			style = settings.font.style_map["Bold"],
			size = 15.0,
		},
		color = colors.white,
		padding_left = 6,
		padding_right = 6,
	},
	label = { drawing = false },
	background = { drawing = false },
})

toggle_btn:subscribe("mouse.clicked", function(_)
	sbar.trigger("swap_menus_and_spaces")
end)

local max_items = 15
---@type table<number, SbarItem>
local menu_items = {}
for i = 1, max_items, 1 do
	local menu = sbar.add("item", "menu." .. i, {
		padding_left = settings.paddings,
		padding_right = settings.paddings,
		drawing = false,
		icon = { drawing = false },
		label = {
			font = {
				style = settings.font.style_map[i == 1 and "Heavy" or "Semibold"],
			},
			padding_left = 6,
			padding_right = 6,
		},
		click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s " .. i,
	})

	menu_items[i] = menu
end

sbar.add("bracket", { "/menu\\..*/" }, {
	background = { drawing = false },
})

local menu_padding = sbar.add("item", "menu.padding", {
	drawing = false,
	width = 5,
})

local function update_menus(_)
	sbar.exec("$CONFIG_DIR/helpers/menus/bin/menus -l", function(menus)
		sbar.set("/menu\\..*/", { drawing = false })
		menu_padding:set({ drawing = true })

		local id = 1
		for menu in string.gmatch(menus, "[^\r\n]+") do
			if id < max_items then
				menu_items[id]:set({ label = menu, drawing = true })
			else
				break
			end
			id = id + 1
		end
	end)
end

menu_watcher:subscribe("front_app_switched", update_menus)

space_menu_swap:subscribe("swap_menus_and_spaces", function(_)
	local drawing = menu_items[1]:query().geometry.drawing == "on"
	if drawing then
		menu_watcher:set({ updates = false })
		sbar.set("/menu\\..*/", { drawing = false })
		sbar.set("/space\\..*/", { drawing = true })
		sbar.set("front_app", { drawing = true })
		toggle_btn:set({ icon = { string = icons.switch.on } })
	else
		menu_watcher:set({ updates = true })
		sbar.set("/space\\..*/", { drawing = false })
		sbar.set("front_app", { drawing = false })
		toggle_btn:set({ icon = { string = icons.switch.off } })
		update_menus()
	end
end)

return menu_watcher
