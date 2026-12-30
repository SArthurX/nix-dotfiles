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

local function refresh_visibility(sid)
  local item = space_items[sid]
  if not item then
    return
  end
  local visible = space_selected[sid] or space_has_apps[sid] or (sid == 1)
  item:set { drawing = visible }
end

for i = 1, 10 do
  local sid = i
  local space = sbar.add("space", "space." .. sid, {
    position = "left",
    space = sid,
    drawing = (sid == 1),
    icon = {
      string = tostring(sid),
      font = settings.font("Bold", 13.0),
      color = colors.text_dim,
      highlight_color = colors.accent,
      padding_left = 8,
      padding_right = 4,
    },
    label = {
      string = "",
      font = settings.app_font(14.0),
      color = colors.text_dim,
      highlight_color = colors.text,
      y_offset = -1,
      padding_left = 2,
      padding_right = 8,
    },
    background = {
      color = colors.transparent,
      corner_radius = 8,
      height = 24,
      border_width = 0,
      border_color = colors.border_active,
    },
    padding_left = 2,
    padding_right = 2,
  })

  space_items[sid] = space
  space_names[#space_names + 1] = space.name
  space_has_apps[sid] = false
  space_selected[sid] = false

  space:subscribe("space_change", function(env)
    local selected = env.SELECTED == "true"
    space_selected[sid] = selected
    refresh_visibility(sid)
    sbar.animate("tanh", 15, function()
      space:set {
        icon = { highlight = selected },
        label = { highlight = selected },
        background = {
          color = selected and colors.pill_active or colors.transparent,
          border_width = selected and 1 or 0,
          border_color = selected and colors.border_active or colors.transparent,
        },
      }
    end)
  end)

  space:subscribe("mouse.clicked", function()
    -- Works seamlessly if yabai is running later; harmless no-op otherwise
    sbar.exec("yabai -m space --focus " .. sid .. " 2>/dev/null || true")
  end)
end

-- Update app icons per space via native macOS space_windows_change event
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
  refresh_visibility(sid)

  sbar.animate("tanh", 10, function()
    item:set {
      label = {
        string = has_apps and table.concat(glyphs, " ") or "",
        drawing = has_apps,
      },
    }
  end)
end)

sbar.add("bracket", "island.spaces", space_names, {
  background = settings.island_bg {
    padding_left = 4,
    padding_right = 4,
  },
})

return space_items
