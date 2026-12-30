local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local latest_cpu = 0

local cpu = sbar.add("graph", "widgets.cpu", 44, {
  position = "right",
  update_freq = 2,
  graph = {
    color = colors.accent_alt,
    fill_color = colors.pill_active,
    line_width = 1.5,
  },
  background = {
    height = 24,
    corner_radius = 8,
    color = colors.transparent,
    drawing = true,
  },
  icon = {
    string = settings.icons.cpu,
    color = colors.accent_alt,
    font = settings.font("Bold", 15.0),
    align = "center",
    padding_left = 8,
    padding_right = 4,
  },
  label = {
    string = "0%",
    font = settings.font("Bold", 11.5),
    color = colors.text,
    align = "right",
    padding_left = 2,
    padding_right = 8,
  },
  padding_left = 2,
  padding_right = 2,
})

local hud_header = sbar.add("item", "widgets.cpu.header", {
  position = "popup." .. cpu.name,
  icon = {
    string = settings.icons.cpu,
    color = colors.accent,
    font = settings.font("Bold", 14.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "SYSTEM TELEMETRY",
    color = colors.accent,
    font = settings.font("Bold", 11.5),
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 6, height = 26 },
})

local cpu_bar = sbar.add("item", "widgets.cpu.bar", {
  position = "popup." .. cpu.name,
  icon = {
    string = "CPU",
    color = colors.accent_alt,
    font = settings.font("Bold", 11.5),
    width = 46,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "░░░░░░░░░░   0%",
    color = colors.text,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

local ram_bar = sbar.add("item", "widgets.cpu.ram", {
  position = "popup." .. cpu.name,
  icon = {
    string = "RAM",
    color = colors.magenta,
    font = settings.font("Bold", 11.5),
    width = 46,
    align = "left",
    padding_left = 12,
  },
  label = {
    string = "░░░░░░░░░░  0/0G",
    color = colors.text,
    font = settings.font("Bold", 12.0),
    padding_right = 12,
  },
})

settings.add_popup_divider(cpu, "top")

local top_items = {}
for i = 1, 3 do
  top_items[i] = sbar.add("item", "widgets.cpu.top." .. i, {
    position = "popup." .. cpu.name,
    icon = {
      string = "#" .. i,
      color = colors.accent,
      font = settings.font("Bold", 11.5),
      width = 28,
      align = "center",
      padding_left = 8,
    },
    label = {
      string = "—",
      color = colors.text,
      font = settings.font("Regular", 12.0),
      max_chars = 28,
      padding_right = 12,
    },
    background = { height = 22 },
  })
end

settings.add_popup_divider(cpu, "bot")

local open_act = sbar.add("item", "widgets.cpu.open", {
  position = "popup." .. cpu.name,
  icon = {
    string = settings.icons.cpu,
    color = colors.accent_alt,
    font = settings.font("Bold", 13.0),
    align = "center",
    width = 28,
    padding_left = 8,
  },
  label = {
    string = "Open Activity Monitor",
    color = colors.text_dim,
    font = settings.font("Regular", 12.0),
    padding_right = 12,
  },
  background = { color = colors.transparent, corner_radius = 6, height = 24 },
})

open_act:subscribe("mouse.entered", function()
  sbar.animate("tanh", 8, function()
    open_act:set { background = { color = colors.pill_active }, label = { color = colors.text } }
  end)
end)
open_act:subscribe("mouse.exited", function()
  sbar.animate("tanh", 8, function()
    open_act:set { background = { color = colors.transparent }, label = { color = colors.text_dim } }
  end)
end)
open_act:subscribe("mouse.clicked", function()
  settings.close_popup(cpu)
  sbar.exec 'open -a "Activity Monitor"'
end)

local cpu_cmd = [[
NCPU=$(sysctl -n hw.ncpu)
ps -A -o %cpu | awk -v n="$NCPU" 'NR>1 { s+=$1 } END { printf "%.0f\n", s / n }'
]]

local telemetry_cmd = [[
TOTAL=$(sysctl -n hw.memsize)
PAGESIZE=$(pagesize)
USED=$(vm_stat | awk -v ps="$PAGESIZE" '
  /Pages active:/ { a=$3 }
  /Pages wired down:/ { w=$4 }
  /Pages occupied by compressor:/ { c=$5 }
  END { gsub(/\./,"",a); gsub(/\./,"",w); gsub(/\./,"",c); printf "%.1f", (a+w+c)*ps/1073741824 }
')
TOTAL_GB=$(awk -v t="$TOTAL" 'BEGIN { printf "%.0f", t/1073741824 }')
UP=$(uptime | sed -E 's/.*up ([^,]+),.*/\1/' | xargs)
echo "RAM|${USED}|${TOTAL_GB}"
echo "UP|${UP}"
ps -Arcwwwxo %cpu,comm | awk 'NR>1 && NR<=4 { pct=$1; $1=""; sub(/^ +/,""); printf "TOP|%5.1f%%  %s\n", pct, $0 }'
]]

local function update_telemetry()
  cpu_bar:set {
    label = { string = string.format("%s %3d%%", settings.bar_meter(latest_cpu, 10), latest_cpu) },
  }
  sbar.exec(telemetry_cmd, function(out)
    local top_idx = 0
    for line in (out or ""):gmatch "[^\r\n]+" do
      local kind, v1, v2 = line:match "^([^|]+)|([^|]+)|?(.*)$"
      if kind == "RAM" then
        local used, total = tonumber(v1) or 0, tonumber(v2) or 1
        local pct = math.floor((used / total) * 100 + 0.5)
        ram_bar:set {
          label = { string = string.format("%s %.1f/%dG", settings.bar_meter(pct, 10), used, total) },
        }
      elseif kind == "UP" then
        hud_header:set { label = { string = "SYSTEM  ·  up " .. v1 } }
      elseif kind == "TOP" then
        top_idx = top_idx + 1
        if top_items[top_idx] then
          top_items[top_idx]:set { label = { string = v1 } }
        end
      end
    end
  end)
end

cpu:subscribe({ "routine", "forced", "system_woke" }, function()
  sbar.exec(cpu_cmd, function(out)
    local load = tonumber((out or ""):match "%d+") or 0
    if load > 100 then
      load = 100
    end
    latest_cpu = load
    cpu:push { load / 100.0 }
    local color = colors.accent_alt
    if load >= 80 then
      color = colors.red
    elseif load >= 50 then
      color = colors.orange
    elseif load >= 30 then
      color = colors.yellow
    end
    cpu:set {
      graph = { color = color },
      icon = { color = color },
      label = { string = string.format("%d%%", load) },
    }
    if settings.is_popup_open(cpu) then
      update_telemetry()
    end
  end)
end)

cpu:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    cpu:set { background = { color = colors.pill_active } }
  end)
end)

cpu:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    cpu:set { background = { color = colors.transparent } }
  end)
end)

cpu:subscribe("mouse.clicked", function()
  settings.toggle_popup(cpu, update_telemetry)
end)

cpu:subscribe("mouse.exited.global", function()
  settings.close_popup(cpu)
end)

return cpu
