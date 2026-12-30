local sbar = require "sketchybar"
local settings = require "settings"
local themes = require "themes"
local colors = settings.colors

local apple = sbar.add("item", "apple", {
  position = "left",
  icon = {
    string = settings.icons.apple,
    font = settings.font("Bold", 17.0),
    color = colors.accent,
    padding_left = 10,
    padding_right = 10,
  },
  label = { drawing = false },
  background = settings.island_bg {
    border_color = colors.border_active,
  },
  popup = {
    align = "left",
  },
  padding_right = 6,
})

local function close_popup()
  apple:set { popup = { drawing = false } }
end

local function add_popup_item(name, icon, label, icon_color, on_click)
  local item = sbar.add("item", "apple." .. name, {
    position = "popup." .. apple.name,
    icon = {
      string = icon,
      color = icon_color or colors.accent_alt,
      font = settings.font("Bold", 14.0),
      padding_left = 10,
      padding_right = 8,
    },
    label = {
      string = label,
      color = colors.text,
      font = settings.font("Regular", 13.0),
      padding_right = 12,
    },
  })
  item:subscribe("mouse.clicked", function()
    close_popup()
    on_click()
  end)
end

-- Live theme switcher entries
for _, key in ipairs(themes.order) do
  local palette = themes.palettes[key]
  local active = (key == settings.theme_name)
  add_popup_item(
    "theme." .. key,
    active and "●" or "○",
    palette.label,
    palette.accent,
    function()
      local f = io.open(themes.state_file, "w")
      if f then
        f:write(key .. "\n")
        f:close()
      end
      sbar.exec "sketchybar --reload"
    end
  )
end

-- System shortcuts
add_popup_item("prefs", "", "System Settings", colors.text_dim, function()
  sbar.exec 'open -a "System Settings"'
end)
add_popup_item("activity", settings.icons.cpu, "Activity Monitor", colors.text_dim, function()
  sbar.exec 'open -a "Activity Monitor"'
end)
add_popup_item("lock", "", "Lock Screen", colors.red, function()
  sbar.exec 'pmset displaysleepnow'
end)

apple:subscribe("mouse.clicked", function()
  apple:set { popup = { drawing = "toggle" } }
end)

apple:subscribe("mouse.exited.global", close_popup)

return apple
