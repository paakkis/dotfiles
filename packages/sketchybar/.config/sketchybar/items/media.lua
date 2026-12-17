local colors = require("colors")
local players = {
	Spotify = true, Music = true, Plexamp = true,
	Safari = true, Firefox = true, ["Google Chrome"] = true,
}

sbar.add("event", "spotify_change", "com.spotify.client.PlaybackStateChanged")
local preview = sbar.add("item", "now_playing", {
	position = "right",
	drawing = false,
	updates = true,
	padding_right = 10,
	background = { color = colors.bar.bg, corner_radius = 9, height = 24 },
	icon = { color = 0xff91ed9c, padding_left = 9, padding_right = 2 },
	label = { color = 0xfff0dcb5, max_chars = 32, padding_right = 9 },
})

local current
local function display(app, playing, title, artist)
	if current == "Spotify" and app ~= "Spotify" then return end
	if not playing or not title or title == "" then
		if current == app then
			current = nil
			preview:set({ drawing = false })
		end
		return
	end
	current = app
	local text = title
	if artist and artist ~= "" then text = text .. " — " .. artist end
	preview:set({
		drawing = true,
		icon = { string = app == "Spotify" and "" or "" },
		label = { string = text },
	})
end

-- Seed an already playing track on reload. Never launch Spotify to fetch metadata.
local function sync_spotify()
	sbar.exec([[
		osascript -e 'if application "Spotify" is running then
			tell application "Spotify"
				if player state is playing then return (name of current track) & tab & (artist of current track)
			end tell
		end if'
	]], function(result)
		local title, artist = result:match("^([^\t]+)\t([^\r\n]*)")
		display("Spotify", title ~= nil, title, artist)
	end)
end

preview:subscribe("spotify_change", function(env)
	local info = env.INFO
	if type(info) == "table" and info["Player State"] then
		display("Spotify", info["Player State"] == "Playing", info.Name, info.Artist)
	else
		sync_spotify()
	end
end)
preview:subscribe("system_woke", sync_spotify)
preview:subscribe("media_change", function(env)
	local info = env.INFO
	if type(info) == "table" and players[info.app] then
		display(info.app, info.state == "playing", info.title, info.artist)
	end
end)
preview:subscribe("mouse.clicked", function()
	if current and players[current] then sbar.exec('open -a "' .. current .. '"') end
end)
sync_spotify()
