local settings = require("settings")
local colors = require("colors")

local function metric(name, color, interval)
	return sbar.add("item", "widgets." .. name:lower(), {
		position = "right",
		padding_left = 4,
		padding_right = 2,
		icon = {
			string = name,
			font = { family = settings.font.text, style = "Bold", size = 12 },
			color = color,
			padding_right = 0,
		},
		label = { string = "--%", width = 32, align = "right" },
		update_freq = interval,
		click_script = "open -a 'Activity Monitor'",
	})
end

local ram = metric("RAM", 0xffe5b875, 5)
local cpu = metric("CPU", 0xff91ed9c, 0)

local function show(item, percent)
	if not percent or percent < 0 or percent > 100 then return end
	item:set({ label = {
		string = string.format("%.0f%%", percent),
		color = percent >= 90 and colors.red or colors.white,
	} })
end

-- Only replace this bar's own sampler when reloading the configuration.
sbar.exec([[
	provider="$CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load"
	pkill -f "^$provider cpu_update " 2>/dev/null
	exec "$provider" cpu_update 3.0
]])
cpu:subscribe("cpu_update", function(env)
	show(cpu, tonumber(env.total_load))
end)

-- Approximate Activity Monitor's memory used, excluding file cache and reclaimable pages.
local total
local function refresh_ram()
	if not total then return end
	sbar.exec("vm_stat", function(stats)
		local page = tonumber(stats:match("page size of (%d+)"))
		local function pages(key)
			return tonumber(stats:match(key .. ":%s*(%d+)"))
		end
		local anon, wired = pages("Anonymous pages"), pages("Pages wired down")
		local compressed, purgeable = pages("Pages occupied by compressor"), pages("Pages purgeable")
		if page and anon and wired and compressed and purgeable then
			show(ram, (anon + wired + compressed - purgeable) * page * 100 / total)
		end
	end)
end
ram:subscribe({ "forced", "routine", "system_woke" }, refresh_ram)
sbar.exec("sysctl -n hw.memsize", function(result)
	total = tonumber(result)
	refresh_ram()
end)
