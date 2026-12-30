local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local battery = sbar.add("item", "widgets.battery", {
  position = "right",
  update_freq = 45,
  icon = {
    string = settings.icons.battery._100,
    color = colors.green,
    font = settings.font("Bold", 15.0),
    align = "center",
    padding_left = 8,
    padding_right = 5,
  },
  label = {
    string = "100%",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    padding_left = 0,
    padding_right = 8,
  },
  background = { color = colors.transparent, corner_radius = 8, height = 24 },
})

local batt_header = sbar.add("item", "widgets.battery.header", {
  position = "popup." .. battery.name,
  icon = {
    string = settings.icons.battery._100,
    color = colors.green,
    font = settings.font("Bold", 14.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "POWER CELL",
    color = colors.accent,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 26 },
})

local charge_bar = sbar.add("item", "widgets.battery.bar", {
  position = "popup." .. battery.name,
  icon = {
    string = "CHG",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 50,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "██████████ 100%",
    color = colors.green,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

settings.add_popup_divider(battery, "mid")

local remaining_item = sbar.add("item", "widgets.battery.remaining", {
  position = "popup." .. battery.name,
  icon = {
    string = "TIME",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 50,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "—",
    color = colors.text,
    font = settings.font("Regular", 12.0),
    padding_right = 12,
  },
})

local power_item = sbar.add("item", "widgets.battery.power", {
  position = "popup." .. battery.name,
  icon = {
    string = "PWR",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 50,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "—",
    color = colors.accent,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

local health_item = sbar.add("item", "widgets.battery.health", {
  position = "popup." .. battery.name,
  icon = {
    string = "HLTH",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 50,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "—",
    color = colors.accent_alt,
    font = settings.font("Regular", 12.0),
    padding_right = 12,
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
    batt_header:set {
      icon = { string = icon, color = col },
      label = { string = charging and "CHARGING  ·  AC" or "ON BATTERY" },
    }
    charge_bar:set {
      label = {
        string = string.format("%s %3d%%", settings.bar_meter(pct, 10), pct),
        color = col,
      },
    }
    remaining_item:set {
      label = {
        string = remaining and (remaining .. " left") or (charging and "Connected" or "Calculating..."),
      },
    }
  end)

  sbar.exec("ioreg -rn AppleSmartBattery", function(out)
    local text = out or ""
    local cyc = tonumber(text:match '"CycleCount"%s*=%s*(%d+)')
    local v = tonumber(text:match '"Voltage"%s*=%s*(%d+)')
    local a = tonumber(text:match '"InstantAmperage"%s*=%s*(%-?%d+)')
    local maxc = tonumber(text:match '"AppleRawMaxCapacity"%s*=%s*(%d+)')
    local desc = tonumber(text:match '"DesignCapacity"%s*=%s*(%d+)')
    if v and a then
      if a > 2147483647 then
        a = a - 18446744073709551616
        if a < -1000000 then
          a = a + 18446744073709551616 - 4294967296
        end
      end
      local watts = (v * a) / 1000000.0
      power_item:set {
        label = {
          string = string.format("%+.1f W", watts),
          color = watts >= 0 and colors.green or colors.orange,
        },
      }
    end
    if maxc and desc and desc > 0 then
      local health = math.floor((maxc * 100.0 / desc) + 0.5)
      health_item:set {
        label = { string = string.format("%d%%  ·  %s cycles", health, cyc or "?") },
      }
    end
  end)
end

battery:subscribe({ "routine", "power_source_change", "system_woke", "forced" }, update_battery)

battery:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    battery:set { background = { color = colors.pill_active } }
  end)
end)

battery:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    battery:set { background = { color = colors.transparent } }
  end)
end)

battery:subscribe("mouse.clicked", function()
  settings.toggle_popup(battery, update_battery)
end)

battery:subscribe("mouse.exited.global", function()
  settings.close_popup(battery)
end)

return battery
