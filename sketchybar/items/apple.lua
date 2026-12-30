local sbar = require "sketchybar"
local settings = require "settings"
local themes = require "themes"
local colors = settings.colors

local apple = sbar.add("item", "apple", {
  position = "left",
  width = 34,
  icon = {
    string = settings.icons.apple,
    font = settings.font("Bold", 16.0),
    color = colors.accent,
    align = "center",
    width = 34,
  },
  label = { drawing = false },
  background = settings.island_bg {
    border_color = colors.border_active,
  },
  popup = { align = "left" },
  padding_left = 0,
  padding_right = 6,
})

sbar.add("item", "apple.header", {
  position = "popup." .. apple.name,
  icon = {
    string = "◈",
    color = colors.accent,
    font = settings.font("Bold", 13.0),
    align = "center",
    width = 26,
    padding_left = 6,
  },
  label = {
    string = "THEME ENGINE",
    color = colors.accent,
    font = settings.font("Bold", 11.5),
    padding_right = 14,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 24 },
})

local function add_popup_item(name, icon, label, icon_color, on_click)
  local item = sbar.add("item", "apple." .. name, {
    position = "popup." .. apple.name,
    icon = {
      string = icon,
      color = icon_color or colors.accent_alt,
      font = settings.font("Bold", 14.0),
      align = "center",
      width = 28,
      padding_left = 6,
      padding_right = 4,
    },
    label = {
      string = label,
      color = colors.text,
      font = settings.font("Regular", 12.5),
      padding_left = 2,
      padding_right = 14,
    },
    background = { color = colors.transparent, corner_radius = 6, height = 26 },
  })
  item:subscribe("mouse.entered", function()
    sbar.animate("tanh", 8, function()
      item:set { background = { color = colors.pill_active } }
    end)
  end)
  item:subscribe("mouse.exited", function()
    sbar.animate("tanh", 8, function()
      item:set { background = { color = colors.transparent } }
    end)
  end)
  item:subscribe("mouse.clicked", function()
    settings.close_popup(apple)
    on_click()
  end)
end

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

settings.add_popup_divider(apple, "sys")

add_popup_item("prefs", "", "System Settings", colors.text_dim, function()
  sbar.exec 'open -a "System Settings"'
end)
add_popup_item("activity", settings.icons.cpu, "Activity Monitor", colors.text_dim, function()
  sbar.exec 'open -a "Activity Monitor"'
end)
add_popup_item("lock", "", "Lock Screen", colors.red, function()
  sbar.exec "pmset displaysleepnow"
end)

apple:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    apple:set {
      background = { color = colors.pill_active, border_color = colors.accent },
      icon = { color = colors.text },
    }
  end)
end)

apple:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    apple:set {
      background = { color = colors.island_bg, border_color = colors.border_active },
      icon = { color = colors.accent },
    }
  end)
end)

apple:subscribe("mouse.clicked", function()
  settings.toggle_popup(apple)
end)

apple:subscribe("mouse.exited.global", function()
  settings.close_popup(apple)
end)

return apple
