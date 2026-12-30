local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local cpu = sbar.add("graph", "widgets.cpu", 42, {
  position = "right",
  update_freq = 2,
  graph = {
    color = colors.accent_alt,
    fill_color = colors.pill_active,
    line_width = 1.5,
  },
  background = {
    height = 22,
    color = colors.transparent,
    drawing = true,
  },
  icon = {
    string = settings.icons.cpu,
    color = colors.accent_alt,
    font = settings.font("Bold", 14.0),
    padding_left = 8,
    padding_right = 4,
  },
  label = {
    string = "0%",
    font = settings.font("Bold", 11.5),
    color = colors.text,
    align = "right",
    padding_left = 2,
    padding_right = 6,
    y_offset = 4,
  },
  padding_left = 2,
  padding_right = 2,
})

local cpu_cmd = [[
NCPU=$(sysctl -n hw.ncpu)
ps -A -o %cpu | awk -v n="$NCPU" 'NR>1 { s+=$1 } END { printf "%.0f\n", s / n }'
]]

cpu:subscribe({ "routine", "forced", "system_woke" }, function()
  sbar.exec(cpu_cmd, function(out)
    local load = tonumber((out or ""):match "%d+") or 0
    if load > 100 then
      load = 100
    end
    cpu:push { load / 100.0 }
    local color = colors.accent_alt
    if load >= 80 then
      color = colors.red
    elseif load >= 50 then
      color = colors.orange
    elseif load >= 30 then
      color = colors.yellow
    end
    cpu:set {
      graph = { color = color },
      icon = { color = color },
      label = { string = string.format("%d%%", load) },
    }
  end)
end)

cpu:subscribe("mouse.clicked", function()
  sbar.exec 'open -a "Activity Monitor"'
end)

return cpu
