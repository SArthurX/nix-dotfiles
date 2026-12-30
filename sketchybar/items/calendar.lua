local sbar = require "sketchybar"
local settings = require "settings"
local colors = settings.colors

local calendar = sbar.add("item", "widgets.calendar", {
  position = "right",
  update_freq = 1,
  icon = {
    string = settings.icons.clock,
    color = colors.accent,
    font = settings.font("Bold", 14.0),
    align = "center",
    padding_left = 8,
    padding_right = 5,
  },
  label = {
    string = "",
    font = settings.font("Bold", 13.0),
    color = colors.text,
    padding_left = 0,
    padding_right = 10,
  },
  background = { color = colors.transparent, corner_radius = 8, height = 24 },
  popup = { align = "right", height = 24 },
})

local view_year = tonumber(os.date "%Y")
local view_month = tonumber(os.date "%m")

local cal_clock = sbar.add("item", "widgets.calendar.clock", {
  position = "popup." .. calendar.name,
  icon = {
    string = settings.icons.clock,
    color = colors.accent,
    font = settings.font("Bold", 15.0),
    align = "center",
    padding_left = 12,
    padding_right = 8,
  },
  label = {
    string = "",
    font = settings.font("Bold", 15.0),
    color = colors.accent,
    padding_right = 12,
  },
  background = { color = colors.pill_bg, corner_radius = 8, height = 30 },
})

local cal_header = sbar.add("item", "widgets.calendar.header", {
  position = "popup." .. calendar.name,
  icon = {
    string = settings.icons.calendar,
    color = colors.accent_alt,
    font = settings.font("Bold", 13.0),
    align = "center",
    padding_left = 12,
    padding_right = 6,
  },
  label = {
    string = "",
    font = settings.font("Bold", 12.5),
    color = colors.text,
    padding_right = 12,
  },
  background = { color = colors.transparent, corner_radius = 6, height = 24 },
})

settings.add_popup_divider(calendar, "top")

sbar.add("item", "widgets.calendar.weekdays", {
  position = "popup." .. calendar.name,
  icon = { drawing = false },
  label = {
    string = " Su  Mo  Tu  We  Th  Fr  Sa ",
    font = settings.font("Bold", 12.0),
    color = colors.accent_alt,
    padding_left = 10,
    padding_right = 10,
  },
  background = { height = 22 },
})

local week_rows = {}
for w = 1, 6 do
  week_rows[w] = sbar.add("item", "widgets.calendar.week." .. w, {
    position = "popup." .. calendar.name,
    icon = { drawing = false },
    label = {
      string = "",
      font = settings.font("Regular", 12.0),
      color = colors.text,
      padding_left = 10,
      padding_right = 10,
    },
    background = { color = colors.transparent, corner_radius = 5, height = 22 },
  })
end

settings.add_popup_divider(calendar, "bot")

local function add_nav(name, icon, label)
  return sbar.add("item", "widgets.calendar." .. name, {
    position = "popup." .. calendar.name,
    icon = {
      string = icon,
      color = colors.accent_alt,
      font = settings.font("Bold", 11.0),
      align = "center",
      width = 28,
      padding_left = 10,
      padding_right = 4,
    },
    label = {
      string = label,
      font = settings.font("Regular", 12.0),
      color = colors.text_dim,
      padding_right = 12,
    },
    background = { color = colors.transparent, corner_radius = 6, height = 24 },
  })
end

local nav_prev = add_nav("prev", "◀", "Previous Month")
local nav_today = add_nav("today", "●", "Jump to Today")
local nav_next = add_nav("next", "▶", "Next Month")

local function days_in_month(y, m)
  local t = os.time { year = y, month = m + 1, day = 0 }
  return tonumber(os.date("%d", t))
end

local function render_calendar()
  local today_y = tonumber(os.date "%Y")
  local today_m = tonumber(os.date "%m")
  local today_d = tonumber(os.date "%d")

  local first_ts = os.time { year = view_year, month = view_month, day = 1 }
  local week_num = os.date("%W", os.time())
  cal_header:set {
    label = { string = string.format("%s  ·  W%s", os.date("%Y %B", first_ts), week_num) },
  }
  nav_today:set {
    drawing = (view_year ~= today_y or view_month ~= today_m),
  }

  local start_wday = tonumber(os.date("%w", first_ts))
  local total_days = days_in_month(view_year, view_month)

  local day = 1
  for w = 1, 6 do
    local cells = {}
    local row_has_day = false
    local row_has_today = false
    for dow = 0, 6 do
      if (w == 1 and dow < start_wday) or day > total_days then
        cells[#cells + 1] = "    "
      else
        row_has_day = true
        if view_year == today_y and view_month == today_m and day == today_d then
          row_has_today = true
          cells[#cells + 1] = string.format("[%2d]", day)
        else
          cells[#cells + 1] = string.format(" %2d ", day)
        end
        day = day + 1
      end
    end
    week_rows[w]:set {
      drawing = row_has_day,
      label = {
        string = table.concat(cells, ""),
        color = row_has_today and colors.accent or colors.text,
        font = settings.font(row_has_today and "Bold" or "Regular", 12.0),
      },
      background = {
        color = row_has_today and colors.pill_active or colors.transparent,
      },
    }
  end
end

local function step_month(delta)
  view_month = view_month + delta
  if view_month > 12 then
    view_month = 1
    view_year = view_year + 1
  elseif view_month < 1 then
    view_month = 12
    view_year = view_year - 1
  end
  render_calendar()
end

local function bind_nav_hover(item, on_click)
  item:subscribe("mouse.entered", function()
    sbar.animate("tanh", 8, function()
      item:set {
        background = { color = colors.pill_active },
        label = { color = colors.text },
      }
    end)
  end)
  item:subscribe("mouse.exited", function()
    sbar.animate("tanh", 8, function()
      item:set {
        background = { color = colors.transparent },
        label = { color = colors.text_dim },
      }
    end)
  end)
  item:subscribe("mouse.clicked", on_click)
end

bind_nav_hover(nav_prev, function() step_month(-1) end)
bind_nav_hover(nav_next, function() step_month(1) end)
bind_nav_hover(nav_today, function()
  view_year = tonumber(os.date "%Y")
  view_month = tonumber(os.date "%m")
  render_calendar()
end)

local function update_clock()
  calendar:set {
    label = { string = os.date "%m/%d %a  %H:%M" },
  }
  if settings.is_popup_open(calendar) then
    cal_clock:set {
      label = { string = os.date "%H:%M:%S  %A" },
    }
  end
end

calendar:subscribe({ "routine", "forced", "system_woke" }, update_clock)

calendar:subscribe("mouse.entered", function()
  sbar.animate("tanh", 10, function()
    calendar:set { background = { color = colors.pill_active } }
  end)
end)

calendar:subscribe("mouse.exited", function()
  sbar.animate("tanh", 10, function()
    calendar:set { background = { color = colors.transparent } }
  end)
end)

calendar:subscribe("mouse.clicked", function()
  settings.toggle_popup(calendar, function()
    view_year = tonumber(os.date "%Y")
    view_month = tonumber(os.date "%m")
    cal_clock:set { label = { string = os.date "%H:%M:%S  %A" } }
    render_calendar()
  end)
end)

calendar:subscribe("mouse.exited.global", function()
  settings.close_popup(calendar)
end)

return calendar
