---@type Colors
local colors = require("colors")
---@type Settings
local settings = require("settings")

local popup_width = 200

-- Read VPN list synchronously at init so popup items exist from the start
local handle = io.popen("scutil --nc list 2>/dev/null | grep -v '^Available'")
local scutil_output = handle and handle:read("*a") or ""
if handle then
	handle:close()
end

local vpn_item = sbar.add("item", "widgets.vpn", {
	position = "right",
	icon = {
		string = "VPN",
		color = colors.grey,
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
	},
	label = { drawing = false },
	update_freq = 30,
	popup = { align = "center", height = 30 },
})

sbar.add("bracket", "widgets.vpn.bracket", { "widgets.vpn" }, {
	background = { drawing = false },
})

sbar.add("item", "widgets.vpn.padding", {
	position = "right",
	width = settings.group_paddings,
})

-- Parse VPN names from scutil output and create popup rows
local vpn_rows = {} -- name -> SbarItem

local function type_icon(line)
	if line:find("microsoft") then
		return "󰠅"
	end
	if line:find("f5") or line:find("bigip") then
		return "󰒋"
	end
	if line:find("paloalto") or line:find("globalprotect") then
		return "󱅾"
	end
	return "󰒃"
end

for line in scutil_output:gmatch("[^\n]+") do
	local name = line:match('"([^"]+)"')
	-- capture line per-iteration for the closure
	local captured_line = line
	if name then
		local icon = type_icon(line)
		local row = sbar.add("item", {
			position = "popup.widgets.vpn",
			icon = {
				align = "left",
				string = icon .. "  " .. name,
				width = math.floor(popup_width * 0.72),
				color = colors.white,
				font = {
					family = settings.font.text,
					style = settings.font.style_map["Regular"],
					size = 12.0,
				},
			},
			label = {
				string = "—",
				width = math.floor(popup_width * 0.28),
				align = "right",
				color = colors.grey,
			},
			width = popup_width,
		})
		vpn_rows[name] = row

		row:subscribe("mouse.clicked", function(_)
			sbar.exec('scutil --nc status "' .. name .. '"', function(status)
				if status:match("Connected") then
					sbar.exec('scutil --nc stop "' .. name .. '"')
				else
					-- Network Extension VPNs (Azure, F5, etc.) can't be started via
					-- scutil --nc start; open their app by bundle ID instead
					local bundle_id = captured_line:match("%[VPN:([%w%.%-%_]+)%]")
					if bundle_id then
						sbar.exec('open -b "' .. bundle_id .. '"')
					else
						sbar.exec('scutil --nc start "' .. name .. '"')
					end
				end
				vpn_item:set({ popup = { drawing = false } })
				sbar.exec("sleep 1 && sketchybar --trigger forced")
			end)
		end)
	end
end

-- GlobalProtect row (detected via utun default route, not scutil)
local gp_row = sbar.add("item", {
	position = "popup.widgets.vpn",
	icon = {
		align = "left",
		string = "󱅾  GlobalProtect",
		width = math.floor(popup_width * 0.72),
		color = colors.white,
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Regular"],
			size = 12.0,
		},
	},
	label = {
		string = "—",
		width = math.floor(popup_width * 0.28),
		align = "right",
		color = colors.grey,
	},
	width = popup_width,
})

gp_row:subscribe("mouse.clicked", function(_)
	sbar.exec(
		'osascript -e \'tell application "System Events" to tell process "GlobalProtect" to click menu bar item 1 of menu bar 2\' &>/dev/null'
	)
	vpn_item:set({ popup = { drawing = false } })
end)

local function hide_popup()
	vpn_item:set({ popup = { drawing = false } })
end

local function update_vpn()
	sbar.exec("scutil --nc list 2>/dev/null | grep -v '^Available'", function(output)
		local any_connected = false

		for name, row in pairs(vpn_rows) do
			local connected = false
			for line in output:gmatch("[^\n]+") do
				if line:find(name, 1, true) then
					if line:match("%(Connected%)") then
						connected = true
						any_connected = true
					end
					break
				end
			end
			row:set({
				label = {
					color = connected and colors.green or colors.grey,
				},
			})
		end

		-- Check GlobalProtect via utun default route (GP doesn't appear in scutil --nc list)
		sbar.exec("netstat -rn | grep '^default' | grep -v 'fe80\\|link#'", function(route_output)
			local gp_connected = route_output and route_output:match("utun%d+") ~= nil

			-- Only count as GP if no other VPN already claimed this utun
			-- (WireGuard via scutil would already be detected above)
			if gp_connected and not any_connected then
				any_connected = true
			end

			gp_row:set({
				label = {
					color = gp_connected and colors.green or colors.grey,
				},
			})

			vpn_item:set({
				icon = { color = any_connected and colors.green or colors.grey },
			})
		end)
	end)
end

vpn_item:subscribe({ "forced", "routine", "network_change", "system_woke" }, update_vpn)

vpn_item:subscribe("mouse.clicked", function(_)
	local drawing = vpn_item:query().popup.drawing
	vpn_item:set({ popup = { drawing = drawing == "off" } })
	if drawing == "off" then
		update_vpn()
	end
end)

vpn_item:subscribe("mouse.exited.global", hide_popup)
