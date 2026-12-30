local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

sbar.begin_config()

sbar.bar {
  height = settings.bar_height,
  position = "top",
  y_offset = 4,
  margin = 10,
  padding_left = 4,
  padding_right = 4,
  color = colors.transparent,
  blur_radius = 0,
  shadow = false,
  sticky = true,
  topmost = "window",
}

sbar.default {
  updates = "when_shown",
  icon = {
    font = settings.font("Bold", 15.0),
    color = colors.text,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
  },
  label = {
    font = settings.font("Bold", 13.0),
    color = colors.text,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
  },
  background = {
    height = settings.island_height,
    corner_radius = settings.corner_radius,
    border_width = 0,
    color = colors.transparent,
  },
  popup = settings.popup_style(),
  padding_left = 3,
  padding_right = 3,
}

-- Left islands
require "items.apple"
require "items.spaces"
require "items.front_app"

-- Center island
require "items.media"

-- Right island (added right-to-left)
local calendar = require "items.calendar"
local battery = require "items.battery"
local wifi = require "items.wifi"
local volume = require "items.volume"
local cpu = require "items.cpu"

sbar.add("bracket", "island.right", {
  calendar.name,
  battery.name,
  wifi.name,
  volume.name,
  cpu.name,
}, {
  background = settings.island_bg {
    padding_left = 6,
    padding_right = 6,
  },
})

sbar.end_config()
sbar.event_loop()
