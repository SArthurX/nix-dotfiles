local sbar = require "sketchybar"
local settings = require "settings"
local app_icons = require "icon_map"
local colors = settings.colors

local front_app = sbar.add("item", "front_app", {
  position = "left",
  padding_left = 6,
  icon = {
    string = ":default:",
    font = settings.app_font(15.0),
    color = colors.accent_alt,
    padding_left = 10,
    padding_right = 4,
    y_offset = -1,
  },
  label = {
    string = "",
    font = settings.font("Bold", 13.0),
    color = colors.text,
    padding_left = 2,
    padding_right = 10,
  },
  background = settings.island_bg(),
})

front_app:subscribe("front_app_switched", function(env)
  local app = env.INFO or ""
  local glyph = app_icons[app] or ":default:"
  sbar.animate("tanh", 12, function()
    front_app:set {
      icon = { string = glyph },
      label = { string = app },
    }
  end)
end)

return front_app
