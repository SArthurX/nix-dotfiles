local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local current_vol = nil
local prev_nonzero_vol = 50
local vol_change_seq = 0
local is_hovered = false
local initialized = false

local volume = sbar.add("item", "widgets.volume", {
  position = "right",
  icon = {
    string = settings.icons.volume.high,
    color = colors.accent,
    font = settings.font("Bold", 15.0),
    align = "center",
    padding_left = 8,
    padding_right = 5,
  },
  label = {
    string = "0%",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    padding_left = 0,
    padding_right = 8,
  },
  background = { color = colors.transparent, corner_radius = 8, height = 24 },
})

local audio_header = sbar.add("item", "widgets.volume.header", {
  position = "popup." .. volume.name,
  icon = {
    string = settings.icons.volume.high,
    color = colors.accent,
    font = settings.font("Bold", 13.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "AUDIO OUTPUT",
    color = colors.accent,
    font = settings.font("Bold", 11.5),
    max_chars = 24,
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 26 },
})

local slider = sbar.add("slider", "widgets.volume.slider", 170, {
  position = "popup." .. volume.name,
  slider = {
    highlight_color = colors.accent,
    background = {
      height = 6,
      corner_radius = 3,
      color = colors.pill_bg,
    },
    knob = {
      string = "●",
      drawing = true,
      font = settings.font("Bold", 13.0),
      color = colors.accent,
    },
  },
  padding_left = 12,
  padding_right = 12,
})

local mute_btn = sbar.add("item", "widgets.volume.mute", {
  position = "popup." .. volume.name,
  icon = {
    string = settings.icons.volume.muted,
    color = colors.text_dim,
    font = settings.font("Bold", 13.0),
    align = "center",
    width = 28,
    padding_left = 8,
  },
  label = {
    string = "Toggle Mute  (or scroll bar)",
    color = colors.text_dim,
    font = settings.font("Regular", 11.5),
    padding_right = 12,
  },
  background = { color = colors.transparent, corner_radius = 6, height = 24 },
})

local function icon_for_volume(v)
  if v == 0 then
    return settings.icons.volume.muted, colors.text_dim
  elseif v < 30 then
    return settings.icons.volume.low, colors.accent_alt
  elseif v < 70 then
    return settings.icons.volume.mid, colors.accent
  else
    return settings.icons.volume.high, colors.accent
  end
end

local function refresh_device()
  sbar.exec(
    [[system_profiler SPAudioDataType 2>/dev/null | awk '/^        [^ ]/{dev=$0; sub(/^ +/,"",dev); sub(/:$/,"",dev)} /Default Output Device: Yes/{print dev; exit}']],
    function(out)
      local dev = (out or ""):gsub("[\r\n]+$", "")
      if dev ~= "" then
        audio_header:set { label = { string = dev } }
      end
    end
  )
end

volume:subscribe("volume_change", function(env)
  local v = tonumber(env.INFO) or 0
  local prev = current_vol
  current_vol = v
  if v > 0 then
    prev_nonzero_vol = v
  end
  local icon, col = icon_for_volume(v)

  if not initialized then
    initialized = true
    volume:set {
      icon = { string = icon, color = col },
      label = { string = string.format("%d%%", v) },
    }
    audio_header:set { icon = { string = icon, color = col } }
    slider:set { slider = { percentage = v } }
    return
  end

  if prev == v then
    return
  end

  sbar.animate("tanh", 10, function()
    volume:set {
      icon = { string = icon, color = col },
      label = { string = string.format("%d%%", v) },
    }
    audio_header:set { icon = { string = icon, color = col } }
    slider:set { slider = { percentage = v } }
  end)

  vol_change_seq = vol_change_seq + 1
  local seq = vol_change_seq
  if not settings.is_popup_open(volume) then
    settings.open_popup(volume)
  end
  sbar.exec("sleep 1.4", function()
    if vol_change_seq == seq and not is_hovered then
      settings.close_popup(volume)
    end
  end)
end)

slider:subscribe("mouse.clicked", function(env)
  local pct = tonumber(env.PERCENTAGE)
  if pct then
    sbar.exec("osascript -e 'set volume output volume " .. math.floor(pct) .. "'")
  end
end)

mute_btn:subscribe("mouse.entered", function()
  sbar.animate("tanh", 8, function()
    mute_btn:set { background = { color = colors.pill_active }, label = { color = colors.text } }
  end)
end)
mute_btn:subscribe("mouse.exited", function()
  sbar.animate("tanh", 8, function()
    mute_btn:set { background = { color = colors.transparent }, label = { color = colors.text_dim } }
  end)
end)
mute_btn:subscribe("mouse.clicked", function()
  local target = current_vol > 0 and 0 or prev_nonzero_vol
  sbar.exec("osascript -e 'set volume output volume " .. target .. "'")
end)

volume:subscribe("mouse.scrolled", function(env)
  local delta = tonumber(env.SCROLL_DELTA) or 0
  if delta == 0 then
    return
  end
  local next_vol = math.max(0, math.min(100, (current_vol or 50) + (delta > 0 and 5 or -5)))
  sbar.exec("osascript -e 'set volume output volume " .. next_vol .. "'")
end)

volume:subscribe("mouse.entered", function()
  is_hovered = true
  sbar.animate("tanh", 10, function()
    volume:set { background = { color = colors.pill_active } }
  end)
end)

volume:subscribe("mouse.exited", function()
  is_hovered = false
  sbar.animate("tanh", 10, function()
    volume:set { background = { color = colors.transparent } }
  end)
end)

volume:subscribe("mouse.clicked", function()
  settings.toggle_popup(volume, refresh_device)
end)

volume:subscribe("mouse.exited.global", function()
  is_hovered = false
  settings.close_popup(volume)
end)

return volume
