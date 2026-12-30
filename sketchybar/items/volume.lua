local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local volume = sbar.add("item", "widgets.volume", {
  position = "right",
  icon = {
    string = settings.icons.volume.high,
    color = colors.accent,
    font = settings.font("Bold", 15.0),
    padding_left = 6,
    padding_right = 4,
  },
  label = {
    string = "0%",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    padding_right = 6,
  },
})

local slider = sbar.add("slider", "widgets.volume.slider", 140, {
  position = "popup." .. volume.name,
  slider = {
    highlight_color = colors.accent,
    background = {
      height = 6,
      corner_radius = 3,
      color = colors.pill_bg,
    },
    knob = {
      string = "●",
      drawing = true,
      font = settings.font("Bold", 12.0),
      color = colors.accent,
    },
  },
  padding_left = 10,
  padding_right = 10,
})

local function icon_for_volume(v)
  if v == 0 then
    return settings.icons.volume.muted, colors.text_dim
  elseif v < 30 then
    return settings.icons.volume.low, colors.accent_alt
  elseif v < 70 then
    return settings.icons.volume.mid, colors.accent
  else
    return settings.icons.volume.high, colors.accent
  end
end

volume:subscribe("volume_change", function(env)
  local v = tonumber(env.INFO) or 0
  local icon, col = icon_for_volume(v)
  volume:set {
    icon = { string = icon, color = col },
    label = { string = string.format("%d%%", v) },
  }
  slider:set { slider = { percentage = v } }
end)

slider:subscribe("mouse.clicked", function(env)
  local pct = tonumber(env.PERCENTAGE)
  if pct then
    sbar.exec("osascript -e 'set volume output volume " .. math.floor(pct) .. "'")
  end
end)

volume:subscribe("mouse.clicked", function()
  volume:set { popup = { drawing = "toggle" } }
end)

volume:subscribe("mouse.exited.global", function()
  volume:set { popup = { drawing = false } }
end)

return volume
