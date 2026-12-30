local sbar = require "sketchybar"
local settings = require "settings"
local app_icons = require "icon_map"
local colors = settings.colors

local front_app = sbar.add("item", "front_app", {
  position = "left",
  padding_left = 6,
  padding_right = 2,
  icon = {
    string = ":default:",
    font = settings.app_font(15.0),
    color = colors.accent_alt,
    align = "center",
    padding_left = 10,
    padding_right = 6,
    y_offset = -1,
  },
  label = {
    string = "",
    font = settings.font("Bold", 13.0),
    color = colors.text,
    padding_left = 0,
    padding_right = 10,
  },
  background = settings.island_bg(),
})

front_app:subscribe("front_app_switched", function(env)
  local app = env.INFO or ""
  local glyph = app_icons[app] or ":default:"
  -- Cyberpunk HUD flash & slide animation on app switch
  front_app:set {
    icon = { string = glyph, color = colors.accent },
    label = { string = app, color = colors.accent },
    background = { border_color = colors.border_active },
  }
  sbar.animate("tanh", 18, function()
    front_app:set {
      icon = { color = colors.accent_alt },
      label = { color = colors.text },
      background = { border_color = colors.border },
    }
  end)
end)

front_app:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    front_app:set {
      background = { border_color = colors.border_active, color = colors.pill_bg },
    }
  end)
end)

front_app:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    front_app:set {
      background = { border_color = colors.border, color = colors.island_bg },
    }
  end)
end)

return front_app
