local M = {}

M.state_file = (os.getenv "HOME" or "") .. "/.config/sketchybar_theme"
M.default_theme = "cyberpunk"

M.order = { "cyberpunk", "tokyo", "passion", "catppuccin" }

M.palettes = {
  cyberpunk = {
    label = "Cyberpunk 2077",
    transparent = 0x00000000,
    island_bg = 0xd90b0d17,
    pill_bg = 0xcc15192b,
    pill_active = 0x45ff2a6d,
    popup_bg = 0xe80b0d17,
    border = 0x8805d9e8,
    border_active = 0xffff2a6d,
    text = 0xffe6edf7,
    text_dim = 0xff7a86a8,
    accent = 0xfffcee0a,     -- Cyber Yellow
    accent_alt = 0xff05d9e8, -- Electric Cyan
    magenta = 0xffff2a6d,    -- Neon Pink
    green = 0xff00ff9f,
    yellow = 0xfffcee0a,
    orange = 0xffff8c42,
    red = 0xffff2a6d,
    blue = 0xff05d9e8,
    shadow = 0x80000000,
  },

  tokyo = {
    label = "Tokyo Night",
    transparent = 0x00000000,
    island_bg = 0xd91a1b26,
    pill_bg = 0xcc24283b,
    pill_active = 0x457aa2f7,
    popup_bg = 0xe816161e,
    border = 0x777aa2f7,
    border_active = 0xffbb9af7,
    text = 0xffc0caf5,
    text_dim = 0xff565f89,
    accent = 0xff7aa2f7,     -- Electric Blue
    accent_alt = 0xffbb9af7, -- Neon Purple
    magenta = 0xffbb9af7,
    green = 0xff9ece6a,
    yellow = 0xffe0af68,
    orange = 0xffff9e64,
    red = 0xfff7768e,
    blue = 0xff7dcfff,
    shadow = 0x80000000,
  },

  passion = {
    label = "Crimson Heat",
    transparent = 0x00000000,
    island_bg = 0xd91a1115,
    pill_bg = 0xcc2a1a21,
    pill_active = 0x45ff4d6d,
    popup_bg = 0xe8180e12,
    border = 0x88ff4d6d,
    border_active = 0xffff9e00,
    text = 0xfffff0f3,
    text_dim = 0xffa87b88,
    accent = 0xffff4d6d,     -- Blazing Coral Red
    accent_alt = 0xffff9e00, -- Molten Amber
    magenta = 0xffff758f,
    green = 0xff7ae582,
    yellow = 0xffffbe0b,
    orange = 0xffff9e00,
    red = 0xffff2e55,
    blue = 0xffff758f,
    shadow = 0x80000000,
  },

  catppuccin = {
    label = "Catppuccin Macchiato",
    transparent = 0x00000000,
    island_bg = 0xd924273a,
    pill_bg = 0xcc363a4f,
    pill_active = 0x45c6a0f6,
    popup_bg = 0xe81e2030,
    border = 0x77c6a0f6,
    border_active = 0xff8aadf4,
    text = 0xffcad3f5,
    text_dim = 0xff8087a2,
    accent = 0xffc6a0f6,     -- Mauve
    accent_alt = 0xff8aadf4, -- Blue
    magenta = 0xfff5bde6,
    green = 0xffa6da95,
    yellow = 0xffeed49f,
    orange = 0xfff5a97f,
    red = 0xffed8796,
    blue = 0xff8aadf4,
    shadow = 0x80000000,
  },
}

function M.current_name()
  local f = io.open(M.state_file, "r")
  if f then
    local name = (f:read "*l" or ""):gsub("%s+", "")
    f:close()
    if M.palettes[name] then
      return name
    end
  end
  return M.default_theme
end

function M.current()
  return M.palettes[M.current_name()]
end

return M
