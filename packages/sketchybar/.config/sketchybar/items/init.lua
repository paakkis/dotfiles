require("items.apple")
require("items.menus")
require("items.spaces")
require("items.front_app")
require("items.calendar")
require("items.media")
require("items.widgets")

-- Section brackets — added last so they wrap already-created items
local colors = require("colors")
local section_bg = {
	color = colors.bar.bg,
	corner_radius = 9,
	border_width = 0,
}

sbar.add("bracket", "section.left", {
	"section.toggle",
	"/menu\\..*/",
	"/space\\..*/",
	"front_app",
}, { background = section_bg })

sbar.add("bracket", "section.center", {
	"calendar",
}, { background = section_bg })

sbar.add("bracket", "section.right", {
	"/widgets\\..*/",
}, { background = section_bg })
