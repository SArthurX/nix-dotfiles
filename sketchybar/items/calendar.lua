local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local calendar = sbar.add("item", "widgets.calendar", {
  position = "right",
  update_freq = 15,
  icon = {
    string = settings.icons.clock,
    color = colors.accent,
    font = settings.font("Bold", 14.0),
    padding_left = 6,
    padding_right = 4,
  },
  label = {
    string = "",
    font = settings.font("Bold", 13.0),
    color = colors.text,
    padding_right = 10,
  },
})

local function update_clock()
  calendar:set {
    label = { string = os.date "%m/%d %a  %H:%M" },
  }
end

calendar:subscribe({ "routine", "forced", "system_woke" }, update_clock)

calendar:subscribe("mouse.clicked", function()
  sbar.exec 'open -a "Calendar"'
end)

return calendar
