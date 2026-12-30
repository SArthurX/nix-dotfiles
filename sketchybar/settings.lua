local sbar = require "sketchybar"
local themes = require "themes"
local colors = themes.current()

local M = {
  colors = colors,
  theme_name = themes.current_name(),
  fonts = {
    text = "MesloLGS NF",
    app = "sketchybar-app-font",
  },
  paddings = 4,
  group_paddings = 6,
  bar_height = 38,
  island_height = 30,
  corner_radius = 10,
  icons = {
    apple = "󰀵",
    chevron = "",
    cpu = "󰍛",
    music = "",
    play = "󰐊",
    pause = "󰏤",
    prev = "󰒮",
    next = "󰒭",
    calendar = "󰃭",
    clock = "󰥔",
    wifi = {
      connected = "󰖩",
      disconnected = "󰖪",
    },
    volume = {
      high = "󰕾",
      mid = "󰖀",
      low = "󰕿",
      muted = "󰝟",
    },
    battery = {
      charging = "󰂄",
      _100 = "󰁹",
      _75 = "󰂀",
      _50 = "󰁾",
      _25 = "󰁼",
      _0 = "󰁺",
    },
  },
}

function M.font(style, size)
  return {
    family = M.fonts.text,
    style = style or "Bold",
    size = size or 13.0,
  }
end

function M.app_font(size)
  return {
    family = M.fonts.app,
    style = "Regular",
    size = size or 15.0,
  }
end

function M.island_bg(override)
  local bg = {
    color = colors.island_bg,
    corner_radius = M.corner_radius,
    height = M.island_height,
    border_width = 1,
    border_color = colors.border,
  }
  if override then
    for k, v in pairs(override) do
      bg[k] = v
    end
  end
  return bg
end

function M.popup_style()
  return {
    align = "center",
    height = 24,
    y_offset = 6,
    blur_radius = 35,
    background = {
      color = colors.popup_bg,
      corner_radius = 12,
      border_width = 1.5,
      border_color = colors.border_active,
      padding_left = 4,
      padding_right = 4,
      shadow = {
        drawing = true,
        color = colors.shadow,
        angle = 90,
        distance = 10,
      },
    },
  }
end

-- Dynamic-Island style expand-down / retract-up popup controller
local open_popups = {}
local anim_seq = {}

function M.close_popup(item, instant)
  local name = item.name
  if not open_popups[name] then
    item:set { popup = { drawing = false } }
    return
  end
  open_popups[name] = nil
  anim_seq[name] = (anim_seq[name] or 0) + 1
  local seq = anim_seq[name]

  if instant then
    item:set { popup = { drawing = false, y_offset = 6 } }
    return
  end

  sbar.animate("sin", 6, function()
    item:set {
      popup = { y_offset = -6 },
    }
  end)
  sbar.exec("sleep 0.1", function()
    if anim_seq[name] == seq then
      item:set {
        popup = {
          drawing = false,
          y_offset = 6,
        },
      }
    end
  end)
end

function M.close_all_popups(except_name)
  for name, item in pairs(open_popups) do
    if name ~= except_name then
      M.close_popup(item, true)
    end
  end
end

function M.open_popup(item)
  local name = item.name
  M.close_all_popups(name)
  open_popups[name] = item
  anim_seq[name] = (anim_seq[name] or 0) + 1

  item:set {
    popup = {
      drawing = true,
      y_offset = -6,
      blur_radius = 35,
      background = {
        color = colors.popup_bg,
        border_color = colors.border_active,
      },
    },
  }
  sbar.animate("tanh", 10, function()
    item:set {
      popup = { y_offset = 6 },
    }
  end)
end

function M.toggle_popup(item, on_open)
  if open_popups[item.name] then
    M.close_popup(item)
  else
    if on_open then
      on_open()
    end
    M.open_popup(item)
  end
end

function M.is_popup_open(item)
  return open_popups[item.name] ~= nil
end

function M.bar_meter(pct, width)
  width = width or 10
  local clamped = math.max(0, math.min(100, pct or 0))
  local filled = math.floor((clamped / 100.0) * width + 0.5)
  return string.rep("█", filled) .. string.rep("░", width - filled)
end

return M
