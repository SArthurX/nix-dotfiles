#!/usr/bin/env sh
set -eu

USER_NAME="${USER:-$(id -un)}"
export PATH="/etc/profiles/per-user/$USER_NAME/bin:$HOME/.nix-profile/bin:/run/current-system/sw/bin:$PATH"

NIX_DIR="$HOME/.config/nix-darwin"
STATE_FILE="$HOME/.config/sketchybar_theme"
GHOSTTY_DIR="$HOME/.config/ghostty"
GHOSTTY_THEME_CONF="$GHOSTTY_DIR/theme.conf"
GHOSTTY_SHADER_OUT="$GHOSTTY_DIR/cursor_smear_active.glsl"
BASE_SHADER="$NIX_DIR/ghostty/shaders/cursor_smear.glsl"
CAVA_DIR="$HOME/.config/cava"
CAVA_CONF="$CAVA_DIR/config"
FF_DIR="$HOME/.config/fastfetch"
FF_CONF="$FF_DIR/config.jsonc"
FF_LOGO="$NIX_DIR/fastfetch/logo.txt"
TMUX_DIR="$HOME/.config/tmux"
TMUX_THEME_CONF="$TMUX_DIR/theme.conf"

usage() {
  CURRENT="cyberpunk"
  if [ -f "$STATE_FILE" ]; then
    CURRENT=$(tr -d ' \n\r' < "$STATE_FILE")
  fi
  echo "Current theme: $CURRENT"
  echo "Usage: theme <cyberpunk|tokyo|passion|catppuccin>"
}

THEME="${1:-}"
if [ -z "$THEME" ]; then
  usage
  exit 0
fi

case "$THEME" in
  cyberpunk)
    THEME_LABEL="Cyberpunk 2077"
    BORDER_ACTIVE="gradient(top_left=0xffff2a6d,bottom_right=0xff05d9e8)"
    BORDER_INACTIVE="0x401a2238"
    GHOSTTY_THEME="Cyberpunk"
    TRAIL_PRIMARY="vec4(1.000, 0.165, 0.427, 1.0)"
    TRAIL_ACCENT="vec4(0.020, 0.851, 0.910, 1.0)"
    CAVA_G1="#05d9e8"
    CAVA_G2="#00ff9f"
    CAVA_G3="#fcee0a"
    CAVA_G4="#ff2a6d"
    FF_C1="38;2;255;42;109"
    FF_C2="38;2;5;217;232"
    FF_C3="38;2;252;238;10"
    FF_BORDER="38;2;5;217;232"
    FF_KEY="38;2;255;42;109"
    FF_TITLE="38;2;252;238;10"
    TMUX_BG="#0b0d17"
    TMUX_SURFACE="#181c30"
    TMUX_FG="#e6edf7"
    TMUX_DIM="#7a86a8"
    TMUX_ACCENT="#ff2a6d"
    TMUX_ALT="#05d9e8"
    TMUX_PREFIX="#fcee0a"
    ;;
  tokyo)
    THEME_LABEL="Tokyo Night"
    BORDER_ACTIVE="gradient(top_left=0xff7aa2f7,bottom_right=0xffbb9af7)"
    BORDER_INACTIVE="0x4024283b"
    GHOSTTY_THEME="TokyoNight"
    TRAIL_PRIMARY="vec4(0.733, 0.604, 0.969, 1.0)"
    TRAIL_ACCENT="vec4(0.478, 0.635, 0.969, 1.0)"
    CAVA_G1="#73daca"
    CAVA_G2="#7dcfff"
    CAVA_G3="#7aa2f7"
    CAVA_G4="#bb9af7"
    FF_C1="38;2;122;162;247"
    FF_C2="38;2;187;154;247"
    FF_C3="38;2;115;218;202"
    FF_BORDER="38;2;122;162;247"
    FF_KEY="38;2;187;154;247"
    FF_TITLE="38;2;125;207;255"
    TMUX_BG="#16161e"
    TMUX_SURFACE="#24283b"
    TMUX_FG="#c0caf5"
    TMUX_DIM="#565f89"
    TMUX_ACCENT="#7aa2f7"
    TMUX_ALT="#bb9af7"
    TMUX_PREFIX="#73daca"
    ;;
  passion)
    THEME_LABEL="Crimson Heat"
    BORDER_ACTIVE="gradient(top_left=0xffff4d6d,bottom_right=0xffff9e00)"
    BORDER_INACTIVE="0x403a1e26"
    GHOSTTY_THEME="Sunset Drive"
    TRAIL_PRIMARY="vec4(1.000, 0.302, 0.427, 1.0)"
    TRAIL_ACCENT="vec4(1.000, 0.620, 0.000, 1.0)"
    CAVA_G1="#ffbe0b"
    CAVA_G2="#ff9e00"
    CAVA_G3="#ff4d6d"
    CAVA_G4="#ff0054"
    FF_C1="38;2;255;77;109"
    FF_C2="38;2;255;158;0"
    FF_C3="38;2;255;190;11"
    FF_BORDER="38;2;255;77;109"
    FF_KEY="38;2;255;158;0"
    FF_TITLE="38;2;255;190;11"
    TMUX_BG="#180e12"
    TMUX_SURFACE="#2a1a21"
    TMUX_FG="#fff0f3"
    TMUX_DIM="#a87b88"
    TMUX_ACCENT="#ff4d6d"
    TMUX_ALT="#ff9e00"
    TMUX_PREFIX="#ffbe0b"
    ;;
  catppuccin)
    THEME_LABEL="Catppuccin Macchiato"
    BORDER_ACTIVE="gradient(top_left=0xffc6a0f6,bottom_right=0xff8aadf4)"
    BORDER_INACTIVE="0x40494d64"
    GHOSTTY_THEME="Catppuccin Macchiato"
    TRAIL_PRIMARY="vec4(0.776, 0.627, 0.965, 1.0)"
    TRAIL_ACCENT="vec4(0.541, 0.678, 0.957, 1.0)"
    CAVA_G1="#8bd5ca"
    CAVA_G2="#8aadf4"
    CAVA_G3="#c6a0f6"
    CAVA_G4="#f5bde6"
    FF_C1="38;2;198;160;246"
    FF_C2="38;2;138;173;244"
    FF_C3="38;2;245;189;230"
    FF_BORDER="38;2;138;173;244"
    FF_KEY="38;2;198;160;246"
    FF_TITLE="38;2;245;189;230"
    TMUX_BG="#1e2030"
    TMUX_SURFACE="#363a4f"
    TMUX_FG="#cad3f5"
    TMUX_DIM="#8087a2"
    TMUX_ACCENT="#c6a0f6"
    TMUX_ALT="#8aadf4"
    TMUX_PREFIX="#f5bde6"
    ;;
  *)
    echo "Unknown theme: $THEME" >&2
    usage >&2
    exit 1
    ;;
esac

# 1. Persist theme state
mkdir -p "$HOME/.config" "$GHOSTTY_DIR" "$CAVA_DIR" "$FF_DIR" "$TMUX_DIR"
printf '%s\n' "$THEME" > "$STATE_FILE"

# 2. Update Ghostty theme + cursor smear shader colors
if [ -f "$BASE_SHADER" ]; then
  sed \
    -e "s|const vec4 TRAIL_COLOR = .*;|const vec4 TRAIL_COLOR = $TRAIL_PRIMARY;|" \
    -e "s|const vec4 TRAIL_COLOR_ACCENT = .*;|const vec4 TRAIL_COLOR_ACCENT = $TRAIL_ACCENT;|" \
    "$BASE_SHADER" > "$GHOSTTY_SHADER_OUT"
fi

cat > "$GHOSTTY_THEME_CONF" <<EOF
theme = $GHOSTTY_THEME
custom-shader = $GHOSTTY_SHADER_OUT
EOF

# 3. Update Cava config (macOS CoreAudio Tap / Linux PipeWire + live theme gradient)
if [ "$(uname -s)" = "Darwin" ]; then
  CAVA_METHOD="coreaudio"
  CAVA_SOURCE="tap"
else
  CAVA_METHOD="pipewire"
  CAVA_SOURCE="auto"
fi

cat > "$CAVA_CONF" <<EOF
[general]
live-config = 1
framerate = 60
autosens = 1
bar_width = 2
bar_spacing = 1

[input]
method = $CAVA_METHOD
source = $CAVA_SOURCE

[color]
gradient = 1
gradient_count = 4
gradient_color_1 = '$CAVA_G1'
gradient_color_2 = '$CAVA_G2'
gradient_color_3 = '$CAVA_G3'
gradient_color_4 = '$CAVA_G4'
EOF

# 4. Update Fastfetch Cyberpunk HUD config
cat > "$FF_CONF" <<EOF
{
  "\$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file",
    "source": "$FF_LOGO",
    "color": {
      "1": "$FF_C1",
      "2": "$FF_C2",
      "3": "$FF_C3"
    },
    "padding": { "top": 0, "left": 1, "right": 3 }
  },
  "display": {
    "separator": "  ",
    "color": {
      "keys": "$FF_KEY",
      "title": "$FF_TITLE"
    },
    "bar": {
      "char": {
        "elapsed": "█",
        "total": "░"
      },
      "width": 10
    },
    "percent": {
      "type": 3
    }
  },
  "modules": [
    {
      "type": "custom",
      "format": "\u001b[${FF_BORDER}m╭─ \u001b[${FF_TITLE}m◈ SYSTEM\u001b[${FF_BORDER}m ─────────────────────────────────\u001b[0m"
    },
    {
      "type": "os",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰀵 OS     "
    },
    {
      "type": "host",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰌢 Host   "
    },
    {
      "type": "kernel",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m Kernel "
    },
    {
      "type": "packages",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰏗 Pkgs   "
    },
    {
      "type": "shell",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m Shell  "
    },
    {
      "type": "terminal",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m Term   "
    },
    {
      "type": "uptime",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰥔 Uptime "
    },
    {
      "type": "custom",
      "format": "\u001b[${FF_BORDER}m├─ \u001b[${FF_TITLE}m◈ HARDWARE\u001b[${FF_BORDER}m ───────────────────────────────\u001b[0m"
    },
    {
      "type": "cpu",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰍛 CPU    "
    },
    {
      "type": "gpu",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰢮 GPU    "
    },
    {
      "type": "memory",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰍛 RAM    "
    },
    {
      "type": "disk",
      "folders": "/",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰋊 Disk   ",
      "format": "{size-percentage-bar} {size-used} / {size-total} ({size-percentage})"
    },
    {
      "type": "battery",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰁹 Batt   ",
      "format": "{capacity-bar} {capacity} ({status})"
    },
    {
      "type": "custom",
      "format": "\u001b[${FF_BORDER}m├─ \u001b[${FF_TITLE}m◈ MATRIX\u001b[${FF_BORDER}m ─────────────────────────────────\u001b[0m"
    },
    {
      "type": "localip",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m󰖩 Net    "
    },
    {
      "type": "custom",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m Theme  ",
      "format": "\u001b[${FF_TITLE}m${THEME_LABEL}\u001b[0m"
    },
    {
      "type": "colors",
      "key": "\u001b[${FF_BORDER}m│ \u001b[${FF_KEY}m◈ Color  ",
      "symbol": "circle"
    },
    {
      "type": "custom",
      "format": "\u001b[${FF_BORDER}m╰────────────────────────────────────────────\u001b[0m"
    }
  ]
}
EOF

# 5. Update Tmux transparent capsule status bar theme (live-reloads running tmux)
cat > "$TMUX_THEME_CONF" <<EOF
# Transparent bar background
set -g status-style "bg=default,fg=$TMUX_FG"
set -g status-left-length 60
set -g status-right-length 80

# Pane & popup borders
set -g pane-border-style "fg=$TMUX_SURFACE"
set -g pane-active-border-style "fg=$TMUX_ACCENT"
set -g popup-border-style "fg=$TMUX_ALT"
set -g message-style "bg=$TMUX_SURFACE,fg=$TMUX_PREFIX,bold"
set -g mode-style "bg=$TMUX_ACCENT,fg=$TMUX_BG,bold"

# Left session capsule (lights up in prefix color when Ctrl+a is active)
set -g status-left "#{?client_prefix,#[fg=$TMUX_PREFIX]#[bg=$TMUX_PREFIX fg=$TMUX_BG bold]  #S #[bg=default fg=$TMUX_PREFIX],#[fg=$TMUX_ACCENT]#[bg=$TMUX_ACCENT fg=$TMUX_BG bold]  #S #[bg=default fg=$TMUX_ACCENT]}  "

# Window capsules
set -g window-status-separator " "
set -g window-status-format "#[fg=$TMUX_SURFACE]#[bg=$TMUX_SURFACE fg=$TMUX_DIM] #I #{?#{==:#W,nvim}, ,#{?#{==:#W,zsh}, ,#{?#{==:#W,lazygit},󰊢 ,}}}#W #[bg=default fg=$TMUX_SURFACE]"
set -g window-status-current-format "#[fg=$TMUX_ALT]#[bg=$TMUX_ALT fg=$TMUX_BG bold] #I #{?#{==:#W,nvim}, ,#{?#{==:#W,zsh}, ,#{?#{==:#W,lazygit},󰊢 ,}}}#W #[bg=default fg=$TMUX_ALT]"

# Right capsules (current folder + clock)
set -g status-right "#[fg=$TMUX_SURFACE]#[bg=$TMUX_SURFACE fg=$TMUX_ALT]  #[fg=$TMUX_FG]#{b:pane_current_path} #[bg=default fg=$TMUX_SURFACE] #[fg=$TMUX_SURFACE]#[bg=$TMUX_SURFACE fg=$TMUX_PREFIX] 󰥔 #[fg=$TMUX_FG bold]%H:%M #[bg=default fg=$TMUX_SURFACE]"
EOF

if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$TMUX_THEME_CONF" >/dev/null 2>&1 || true
  tmux refresh-client -S >/dev/null 2>&1 || true
fi

# 6. Live-update JankyBorders (instant IPC, no restart needed)
if command -v borders >/dev/null 2>&1; then
  borders "active_color=$BORDER_ACTIVE" "inactive_color=$BORDER_INACTIVE" >/dev/null 2>&1 || true
fi

# 7. Reload SketchyBar
if command -v sketchybar >/dev/null 2>&1; then
  sketchybar --reload >/dev/null 2>&1 || true
fi

echo "Switched theme to: $THEME (SketchyBar + JankyBorders + Ghostty + Cava + Fastfetch + Tmux)"
echo "Tip: press Cmd+Shift+, in Ghostty to reload open terminals immediately."
