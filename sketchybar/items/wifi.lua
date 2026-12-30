local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local current_ip = ""
local prev_rx, prev_tx, prev_ts = nil, nil, nil

local wifi = sbar.add("item", "widgets.wifi", {
  position = "right",
  update_freq = 5,
  width = 30,
  icon = {
    string = settings.icons.wifi.connected,
    color = colors.green,
    font = settings.font("Bold", 15.0),
    align = "center",
    width = 30,
  },
  label = { drawing = false },
  background = { color = colors.transparent, corner_radius = 8, height = 24 },
})

local net_header = sbar.add("item", "widgets.wifi.header", {
  position = "popup." .. wifi.name,
  icon = {
    string = "●",
    color = colors.green,
    font = settings.font("Bold", 11.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "NETWORK  ·  ONLINE",
    color = colors.accent,
    font = settings.font("Bold", 11.5),
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 26 },
})

local ssid_item = sbar.add("item", "widgets.wifi.ssid", {
  position = "popup." .. wifi.name,
  icon = {
    string = "SSID",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 48,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "Checking...",
    color = colors.text,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

local speed_item = sbar.add("item", "widgets.wifi.speed", {
  position = "popup." .. wifi.name,
  icon = {
    string = "RATE",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 48,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "↓ 0 KB/s   ↑ 0 KB/s",
    color = colors.accent_alt,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

settings.add_popup_divider(wifi, "ip")

local ip_item = sbar.add("item", "widgets.wifi.ip", {
  position = "popup." .. wifi.name,
  icon = {
    string = "IP",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    width = 48,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "—",
    color = colors.green,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
  background = { color = colors.transparent, corner_radius = 6, height = 24 },
})

local function format_rate(bps)
  if bps >= 1048576 then
    return string.format("%.1f MB/s", bps / 1048576)
  else
    return string.format("%.0f KB/s", bps / 1024)
  end
end

ip_item:subscribe("mouse.entered", function()
  sbar.animate("tanh", 8, function()
    ip_item:set { background = { color = colors.pill_active } }
  end)
end)
ip_item:subscribe("mouse.exited", function()
  sbar.animate("tanh", 8, function()
    ip_item:set { background = { color = colors.transparent } }
  end)
end)
ip_item:subscribe("mouse.clicked", function()
  if current_ip ~= "" then
    sbar.exec("printf '%s' " .. current_ip .. " | pbcopy")
    ip_item:set { label = { string = "✓ Copied!", color = colors.accent } }
    sbar.exec("sleep 1.2", function()
      ip_item:set { label = { string = current_ip, color = colors.green } }
    end)
  end
end)

local function update_wifi()
  sbar.exec("ipconfig getifaddr en0 2>/dev/null || true", function(ip_out)
    local ip = (ip_out or ""):gsub("%s+", "")
    current_ip = ip
    local connected = ip ~= ""
    wifi:set {
      icon = {
        string = connected and settings.icons.wifi.connected or settings.icons.wifi.disconnected,
        color = connected and colors.green or colors.red,
      },
    }
    net_header:set {
      icon = { color = connected and colors.green or colors.red },
      label = { string = connected and "NETWORK  ·  ONLINE" or "NETWORK  ·  OFFLINE" },
    }
    ip_item:set { label = { string = connected and (ip .. "  (copy)") or "Offline" } }

    if connected then
      sbar.exec("networksetup -getairportnetwork en0 2>/dev/null || true", function(ssid_out)
        local ssid = (ssid_out or ""):match "Current Wi%-Fi Network:%s*(.-)%s*$"
        if not ssid or ssid == "" or ssid:find "redacted" then
          ssid = "Wi-Fi (en0)"
        end
        ssid_item:set { label = { string = ssid } }
      end)
    else
      ssid_item:set { label = { string = "Disconnected" } }
    end
  end)

  sbar.exec("netstat -ibn | awk '$1==\"en0\" && $3~/Link/ { print $7, $10; exit }'", function(out)
    local rx, tx = (out or ""):match "(%d+)%s+(%d+)"
    rx, tx = tonumber(rx), tonumber(tx)
    local now = os.time()
    if rx and tx then
      if prev_rx and prev_tx and prev_ts and now > prev_ts then
        local dt = now - prev_ts
        local rx_s = math.max(0, (rx - prev_rx) / dt)
        local tx_s = math.max(0, (tx - prev_tx) / dt)
        speed_item:set {
          label = { string = string.format("↓ %s   ↑ %s", format_rate(rx_s), format_rate(tx_s)) },
        }
      end
      prev_rx, prev_tx, prev_ts = rx, tx, now
    end
  end)
end

wifi:subscribe({ "wifi_change", "routine", "forced", "system_woke" }, update_wifi)

wifi:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    wifi:set { background = { color = colors.pill_active } }
  end)
end)

wifi:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    wifi:set { background = { color = colors.transparent } }
  end)
end)

wifi:subscribe("mouse.clicked", function()
  settings.toggle_popup(wifi, update_wifi)
end)

wifi:subscribe("mouse.exited.global", function()
  settings.close_popup(wifi)
end)

return wifi
