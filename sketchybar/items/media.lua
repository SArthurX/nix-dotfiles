local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local active_player = nil

local media = sbar.add("item", "media", {
  position = "center",
  drawing = false,
  update_freq = 2,
  icon = {
    string = settings.icons.music,
    color = colors.magenta,
    font = settings.font("Bold", 15.0),
    padding_left = 10,
    padding_right = 6,
  },
  label = {
    string = "",
    color = colors.text,
    font = settings.font("Bold", 12.5),
    max_chars = 38,
    padding_right = 10,
  },
  background = settings.island_bg {
    border_color = colors.border_active,
  },
})

local controls = sbar.add("item", "media.controls", {
  position = "popup." .. media.name,
  icon = { drawing = false },
  label = {
    string = "Click bar to Play / Pause",
    font = settings.font("Regular", 11.5),
    color = colors.text_dim,
    padding_left = 10,
    padding_right = 10,
  },
})

local function add_ctrl(name, icon, label, cmd_action)
  local btn = sbar.add("item", "media." .. name, {
    position = "popup." .. media.name,
    icon = {
      string = icon,
      color = colors.accent,
      font = settings.font("Bold", 14.0),
      padding_left = 10,
      padding_right = 6,
    },
    label = {
      string = label,
      color = colors.text,
      font = settings.font("Regular", 12.5),
      padding_right = 12,
    },
  })
  btn:subscribe("mouse.clicked", function()
    if active_player then
      sbar.exec('osascript -e \'tell application "' .. active_player .. '" to ' .. cmd_action .. "'")
    end
    media:set { popup = { drawing = false } }
  end)
end

add_ctrl("prev", settings.icons.prev, "Previous Track", "previous track")
add_ctrl("toggle", settings.icons.play .. "/" .. settings.icons.pause, "Play / Pause", "playpause")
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
      media:set { drawing = false, popup = { drawing = false } }
      return
    end
    local app, _, track, artist = line:match "^([^|]+)|([^|]+)|([^|]*)|(.*)$"
    if not app or track == "" then
      media:set { drawing = false }
      return
    end
    active_player = app
    local text = (artist and artist ~= "") and (track .. " — " .. artist) or track
    controls:set { label = { string = app .. " · Now Playing" } }
    sbar.animate("tanh", 12, function()
      media:set {
        drawing = true,
        label = { string = text },
      }
    end)
  end)
end

media:subscribe({ "routine", "forced", "system_woke" }, update_media)

media:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    media:set { popup = { drawing = "toggle" } }
  elseif active_player then
    sbar.exec('osascript -e \'tell application "' .. active_player .. '" to playpause\'')
    sbar.exec("sleep 0.2", update_media)
  end
end)

media:subscribe("mouse.exited.global", function()
  media:set { popup = { drawing = false } }
end)

return media
