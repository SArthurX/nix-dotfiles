local sbar = require "sketchybar"
local settings = require "settings"
local app_icons = require "icon_map"
local colors = settings.colors

local space_names = {}
local space_items = {}
local space_has_apps = {}
local space_selected = {}

local function icon_for(app)
  return app_icons[app] or ":default:"
end

local function style_space(sid, hovered)
  local item = space_items[sid]
  if not item then
    return
  end
  local selected = space_selected[sid]
  local has_apps = space_has_apps[sid]

  -- Symmetric padding for empty spaces; smooth expand for active space
  local pad_l = selected and 11 or 9
  local pad_r_icon = has_apps and 4 or pad_l
  local pad_r_label = selected and 11 or 9

  local bg_color = colors.transparent
  local border_w = 0
  local border_col = colors.transparent
  if selected then
    bg_color = colors.pill_active
    border_w = 1
    border_col = colors.border_active
  elseif hovered then
    bg_color = colors.pill_bg
    border_w = 1
    border_col = colors.border
  end

  sbar.animate("tanh", 14, function()
    item:set {
      icon = {
        highlight = selected,
        color = hovered and colors.text or colors.text_dim,
        padding_left = pad_l,
        padding_right = pad_r_icon,
      },
      label = {
        highlight = selected,
        color = hovered and colors.text or colors.text_dim,
        padding_left = has_apps and 2 or 0,
        padding_right = has_apps and pad_r_label or 0,
      },
      background = {
        color = bg_color,
        border_width = border_w,
        border_color = border_col,
      },
    }
  end)
end

for i = 1, 10 do
  local sid = i
  local space = sbar.add("space", "space." .. sid, {
    position = "left",
    space = sid,
    drawing = true,
    icon = {
      string = tostring(sid),
      font = settings.font("Bold", 13.0),
      align = "center",
      color = colors.text_dim,
      highlight_color = colors.accent,
      padding_left = 9,
      padding_right = 9,
    },
    label = {
      string = "",
      drawing = false,
      font = settings.app_font(14.0),
      color = colors.text_dim,
      highlight_color = colors.text,
      y_offset = -1,
      padding_left = 0,
      padding_right = 0,
    },
    background = {
      color = colors.transparent,
      corner_radius = 8,
      height = 24,
      border_width = 0,
      border_color = colors.transparent,
    },
    padding_left = 2,
    padding_right = 2,
  })

  space_items[sid] = space
  space_names[#space_names + 1] = space.name
  space_has_apps[sid] = false
  space_selected[sid] = false

  space:subscribe("space_change", function(env)
    space_selected[sid] = (env.SELECTED == "true")
    style_space(sid, false)
  end)

  space:subscribe("mouse.entered", function()
    style_space(sid, true)
  end)

  space:subscribe("mouse.exited", function()
    style_space(sid, false)
  end)

  space:subscribe("mouse.clicked", function()
    sbar.exec("yabai -m space --focus " .. sid .. " 2>/dev/null || true")
  end)
end

local space_observer = sbar.add("item", "spaces.observer", {
  drawing = false,
  updates = true,
})

space_observer:subscribe("space_windows_change", function(env)
  local info = env.INFO
  if type(info) ~= "table" or not info.space then
    return
  end
  local sid = tonumber(info.space)
  local item = space_items[sid]
  if not item then
    return
  end

  local glyphs = {}
  if type(info.apps) == "table" then
    local app_list = {}
    for app, _ in pairs(info.apps) do
      app_list[#app_list + 1] = app
    end
    table.sort(app_list)
    for _, app in ipairs(app_list) do
      glyphs[#glyphs + 1] = icon_for(app)
    end
  end

  local has_apps = #glyphs > 0
  space_has_apps[sid] = has_apps

  item:set {
    label = {
      string = has_apps and table.concat(glyphs, " ") or "",
      drawing = has_apps,
    },
  }
  style_space(sid, false)
end)

sbar.add("bracket", "island.spaces", space_names, {
  background = settings.island_bg {
    padding_left = 4,
    padding_right = 4,
  },
})

return space_items
