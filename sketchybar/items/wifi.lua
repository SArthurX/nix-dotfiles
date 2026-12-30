local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local current_ip = ""

local wifi = sbar.add("item", "widgets.wifi", {
  position = "right",
  update_freq = 15,
  icon = {
    string = settings.icons.wifi.connected,
    color = colors.green,
    font = settings.font("Bold", 15.0),
    padding_left = 6,
    padding_right = 6,
  },
  label = { drawing = false },
})

local ssid_item = sbar.add("item", "widgets.wifi.ssid", {
  position = "popup." .. wifi.name,
  icon = {
    string = "SSID",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    padding_left = 10,
    padding_right = 8,
  },
  label = {
    string = "Checking...",
    color = colors.text,
    font = settings.font("Bold", 12.0),
    padding_right = 10,
  },
})

local ip_item = sbar.add("item", "widgets.wifi.ip", {
  position = "popup." .. wifi.name,
  icon = {
    string = "IP",
    color = colors.text_dim,
    font = settings.font("Bold", 11.5),
    padding_left = 10,
    padding_right = 8,
  },
  label = {
    string = "—",
    color = colors.accent_alt,
    font = settings.font("Bold", 12.0),
    padding_right = 10,
  },
})

ip_item:subscribe("mouse.clicked", function()
  if current_ip ~= "" then
    sbar.exec("printf '%s' " .. current_ip .. " | pbcopy")
    ip_item:set { label = { string = "Copied!" } }
  end
  wifi:set { popup = { drawing = false } }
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
    ip_item:set { label = { string = connected and ip or "Offline" } }

    if connected then
      sbar.exec("networksetup -getairportnetwork en0 2>/dev/null || true", function(ssid_out)
        local ssid = (ssid_out or ""):match "Current Wi%-Fi Network:%s*(.-)%s*$"
        if not ssid or ssid == "" or ssid:find "redacted" then
          ssid = "Connected (en0)"
        end
        ssid_item:set { label = { string = ssid } }
      end)
    else
      ssid_item:set { label = { string = "Disconnected" } }
    end
  end)
end

wifi:subscribe({ "wifi_change", "routine", "forced", "system_woke" }, update_wifi)

wifi:subscribe("mouse.clicked", function()
  update_wifi()
  wifi:set { popup = { drawing = "toggle" } }
end)

wifi:subscribe("mouse.exited.global", function()
  wifi:set { popup = { drawing = false } }
end)

return wifi
