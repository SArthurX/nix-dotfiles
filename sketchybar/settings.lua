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
    height = 30,
    blur_radius = 25,
    background = {
      color = colors.popup_bg,
      corner_radius = 10,
      border_width = 1,
      border_color = colors.border_active,
      shadow = { drawing = true },
    },
  }
end

return M
