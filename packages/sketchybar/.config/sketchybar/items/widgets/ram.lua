---@type Colors
local colors = require("colors")
---@type Settings
local settings = require("settings")

sbar.exec("killall cpu_load >/dev/null; $CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load cpu_update 2.0")

local cpu_graph = sbar.add("graph", "widgets.cpu", 60, {
	position = "right",
	graph = {
		color = colors.blue,
		fill_color = colors.with_alpha(colors.blue, 0.3),
	},
	background = {
		height = 20,
		color = colors.with_alpha(colors.bg1, 0.6),
		border_color = { alpha = 0 },
		drawing = true,
		corner_radius = 3,
	},
	label = {
		string = "??%",
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 11.0,
		},
		align = "center",
		padding_right = 0,
		width = 60,
		y_offset = 4,
		color = colors.white,
	},
	padding_right = settings.paddings,
})

local ram_graph = sbar.add("graph", "widgets.ram", 60, {
	position = "right",
	graph = {
		color = colors.magenta,
		fill_color = colors.with_alpha(colors.magenta, 0.3),
	},
	background = {
		height = 20,
		color = colors.with_alpha(colors.bg1, 0.6),
		border_color = { alpha = 0 },
		drawing = true,
		corner_radius = 3,
	},
	label = {
		string = "--/--GB",
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 11.0,
		},
		align = "center",
		padding_right = 0,
		width = 60,
		y_offset = 4,
		color = colors.white,
	},
	update_freq = 5,
	padding_right = settings.paddings,
})

cpu_graph:subscribe("cpu_update", function(env)
	local load = tonumber(env.total_load) or 0
	cpu_graph:push({ load / 100.0 })

	local color = colors.blue
	if load > 80 then color = colors.red
	elseif load > 60 then color = colors.orange
	elseif load > 30 then color = colors.yellow
	end

	cpu_graph:set({
		graph = { color = color },
		label = string.format("%d%%", load),
	})
end)

ram_graph:subscribe({ "forced", "routine" }, function(_)
	sbar.exec(
		"ps=$(sysctl -n hw.pagesize); tb=$(sysctl -n hw.memsize); vm_stat | awk -v ps=\"$ps\" -v tb=\"$tb\" '/Pages active/{a=$3+0}/Pages wired down/{w=$4+0}END{used=(a+w)*ps;printf \"%.0f %.0f\\n\",used/1073741824,tb/1073741824}'",
		function(output)
			local used, total = output:match("([%d%.]+)%s+([%d%.]+)")
			used = tonumber(used) or 0
			total = tonumber(total) or 0
			local pct = total > 0 and (used / total) or 0
			ram_graph:push({ pct })
			ram_graph:set({ label = string.format("%.0f/%.0fGB", used, total) })
		end
	)
end)

cpu_graph:subscribe("mouse.clicked", function(_)
	sbar.exec("open -a 'Activity Monitor'")
end)
ram_graph:subscribe("mouse.clicked", function(_)
	sbar.exec("open -a 'Activity Monitor'")
end)
