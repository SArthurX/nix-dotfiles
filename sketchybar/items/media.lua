local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local active_player = nil
local pulse_state = false

local media = sbar.add("item", "media", {
  position = "center",
  drawing = false,
  update_freq = 2,
  icon = {
    string = settings.icons.music,
    color = colors.magenta,
    font = settings.font("Bold", 14.0),
    align = "center",
    padding_left = 10,
    padding_right = 6,
  },
  label = {
    string = "",
    color = colors.text,
    font = settings.font("Bold", 12.5),
    max_chars = 36,
    padding_left = 0,
    padding_right = 10,
  },
  background = settings.island_bg {
    border_color = colors.border_active,
  },
})

local media_header = sbar.add("item", "media.header", {
  position = "popup." .. media.name,
  icon = {
    string = settings.icons.music,
    color = colors.magenta,
    font = settings.font("Bold", 13.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "NOW PLAYING",
    font = settings.font("Bold", 11.5),
    color = colors.accent,
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 26 },
})

local track_item = sbar.add("item", "media.track", {
  position = "popup." .. media.name,
  icon = { drawing = false },
  label = {
    string = "",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    max_chars = 32,
    padding_left = 12,
    padding_right = 12,
  },
  background = { height = 22 },
})

local artist_item = sbar.add("item", "media.artist", {
  position = "popup." .. media.name,
  icon = { drawing = false },
  label = {
    string = "",
    font = settings.font("Regular", 11.5),
    color = colors.text_dim,
    max_chars = 32,
    padding_left = 12,
    padding_right = 12,
  },
  background = { height = 20 },
})

settings.add_popup_divider(media, "ctrl")

local function add_ctrl(name, icon, label, cmd_action)
  local btn = sbar.add("item", "media." .. name, {
    position = "popup." .. media.name,
    icon = {
      string = icon,
      color = colors.accent_alt,
      font = settings.font("Bold", 14.0),
      align = "center",
      width = 28,
      padding_left = 8,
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
  btn:subscribe("mouse.entered", function()
    sbar.animate("tanh", 8, function()
      btn:set { background = { color = colors.pill_active } }
    end)
  end)
  btn:subscribe("mouse.exited", function()
    sbar.animate("tanh", 8, function()
      btn:set { background = { color = colors.transparent } }
    end)
  end)
  btn:subscribe("mouse.clicked", function()
    if active_player then
      sbar.exec('osascript -e \'tell application "' .. active_player .. '" to ' .. cmd_action .. "'")
    end
  end)
end

add_ctrl("prev", settings.icons.prev, "Previous Track", "previous track")
add_ctrl("toggle", settings.icons.play, "Play / Pause", "playpause")
add_ctrl("next", settings.icons.next, "Next Track", "next track")

local query_cmd = [[
osascript -e '
if application "Spotify" is running then
  tell application "Spotify"
    if player state is playing then
      return "Spotify|playing|" & (name of current track) & "|" & (artist of current track)
    end if
  end tell
end if
if application "Music" is running then
  tell application "Music"
    if player state is playing then
      return "Music|playing|" & (name of current track) & "|" & (artist of current track)
    end if
  end tell
end if
return ""
' 2>/dev/null
]]

local function update_media()
  sbar.exec(query_cmd, function(out)
    local line = (out or ""):gsub("[\r\n]+$", "")
    if line == "" then
      active_player = nil
      settings.close_popup(media)
      media:set { drawing = false }
      return
    end
    local app, _, track, artist = line:match "^([^|]+)|([^|]+)|([^|]*)|(.*)$"
    if not app or track == "" then
      media:set { drawing = false }
      return
    end
    active_player = app
    pulse_state = not pulse_state
    local text = (artist and artist ~= "") and (track .. " — " .. artist) or track
    media_header:set { label = { string = string.upper(app) .. "  ·  PLAYING" } }
    track_item:set { label = { string = track } }
    artist_item:set { label = { string = artist or "" } }
    sbar.animate("sin", 20, function()
      media:set {
        drawing = true,
        icon = { color = pulse_state and colors.accent or colors.magenta },
        label = { string = text },
        background = {
          border_color = pulse_state and colors.border_active or colors.border,
        },
      }
    end)
  end)
end

media:subscribe({ "routine", "forced", "system_woke" }, update_media)

media:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    media:set { background = { color = colors.pill_bg } }
  end)
end)

media:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    media:set { background = { color = colors.island_bg } }
  end)
end)

media:subscribe("mouse.clicked", function()
  settings.toggle_popup(media, update_media)
end)

media:subscribe("mouse.exited.global", function()
  settings.close_popup(media)
end)

return media
