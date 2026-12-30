local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local battery = sbar.add("item", "widgets.battery", {
  position = "right",
  update_freq = 60,
  icon = {
    string = settings.icons.battery._100,
    color = colors.green,
    font = settings.font("Bold", 15.0),
    padding_left = 6,
    padding_right = 4,
  },
  label = {
    string = "100%",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    padding_right = 6,
  },
})

local remaining_item = sbar.add("item", "widgets.battery.remaining", {
  position = "popup." .. battery.name,
  icon = {
    string = "Time",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    padding_left = 10,
    padding_right = 8,
  },
  label = {
    string = "—",
    color = colors.text,
    font = settings.font("Bold", 12.0),
    padding_right = 10,
  },
})

local function update_battery()
  sbar.exec("pmset -g batt", function(out)
    local pct = tonumber((out or ""):match "(%d+)%%") or 0
    local charging = (out or ""):find "AC Power" ~= nil
    local remaining = (out or ""):match "(%d+:%d+) remaining"

    local icon, col
    if charging then
      icon = settings.icons.battery.charging
      col = colors.green
    elseif pct >= 85 then
      icon = settings.icons.battery._100
      col = colors.green
    elseif pct >= 60 then
      icon = settings.icons.battery._75
      col = colors.green
    elseif pct >= 35 then
      icon = settings.icons.battery._50
      col = colors.yellow
    elseif pct >= 15 then
      icon = settings.icons.battery._25
      col = colors.orange
    else
      icon = settings.icons.battery._0
      col = colors.red
    end

    battery:set {
      icon = { string = icon, color = col },
      label = { string = string.format("%d%%", pct) },
    }
    remaining_item:set {
      label = {
        string = remaining and (remaining .. " left") or (charging and "AC Power" or "Calculating..."),
      },
    }
  end)
end

battery:subscribe({ "routine", "power_source_change", "system_woke", "forced" }, update_battery)

battery:subscribe("mouse.clicked", function()
  update_battery()
  battery:set { popup = { drawing = "toggle" } }
end)

battery:subscribe("mouse.exited.global", function()
  battery:set { popup = { drawing = false } }
end)

return battery
