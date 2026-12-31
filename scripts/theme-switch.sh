#!/usr/bin/env sh
set -eu

NIX_DIR="$HOME/.config/nix-darwin"
STATE_FILE="$HOME/.config/sketchybar_theme"
GHOSTTY_DIR="$HOME/.config/ghostty"
GHOSTTY_THEME_CONF="$GHOSTTY_DIR/theme.conf"
GHOSTTY_SHADER_OUT="$GHOSTTY_DIR/cursor_smear_active.glsl"
BASE_SHADER="$NIX_DIR/ghostty/shaders/cursor_smear.glsl"
CAVA_DIR="$HOME/.config/cava"
CAVA_CONF="$CAVA_DIR/config"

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
    BORDER_ACTIVE="gradient(top_left=0xffff2a6d,bottom_right=0xff05d9e8)"
    BORDER_INACTIVE="0x401a2238"
    GHOSTTY_THEME="Cyberpunk"
    TRAIL_PRIMARY="vec4(1.000, 0.165, 0.427, 1.0)"
    TRAIL_ACCENT="vec4(0.020, 0.851, 0.910, 1.0)"
    CAVA_G1="#05d9e8"
    CAVA_G2="#00ff9f"
    CAVA_G3="#fcee0a"
    CAVA_G4="#ff2a6d"
    ;;
  tokyo)
    BORDER_ACTIVE="gradient(top_left=0xff7aa2f7,bottom_right=0xffbb9af7)"
    BORDER_INACTIVE="0x4024283b"
    GHOSTTY_THEME="TokyoNight"
    TRAIL_PRIMARY="vec4(0.733, 0.604, 0.969, 1.0)"
    TRAIL_ACCENT="vec4(0.478, 0.635, 0.969, 1.0)"
    CAVA_G1="#73daca"
    CAVA_G2="#7dcfff"
    CAVA_G3="#7aa2f7"
    CAVA_G4="#bb9af7"
    ;;
  passion)
    BORDER_ACTIVE="gradient(top_left=0xffff4d6d,bottom_right=0xffff9e00)"
    BORDER_INACTIVE="0x403a1e26"
    GHOSTTY_THEME="Sunset Drive"
    TRAIL_PRIMARY="vec4(1.000, 0.302, 0.427, 1.0)"
    TRAIL_ACCENT="vec4(1.000, 0.620, 0.000, 1.0)"
    CAVA_G1="#ffbe0b"
    CAVA_G2="#ff9e00"
    CAVA_G3="#ff4d6d"
    CAVA_G4="#ff0054"
    ;;
  catppuccin)
    BORDER_ACTIVE="gradient(top_left=0xffc6a0f6,bottom_right=0xff8aadf4)"
    BORDER_INACTIVE="0x40494d64"
    GHOSTTY_THEME="Catppuccin Macchiato"
    TRAIL_PRIMARY="vec4(0.776, 0.627, 0.965, 1.0)"
    TRAIL_ACCENT="vec4(0.541, 0.678, 0.957, 1.0)"
    CAVA_G1="#8bd5ca"
    CAVA_G2="#8aadf4"
    CAVA_G3="#c6a0f6"
    CAVA_G4="#f5bde6"
    ;;
  *)
    echo "Unknown theme: $THEME" >&2
    usage >&2
    exit 1
    ;;
esac

# 1. Persist theme state
mkdir -p "$HOME/.config" "$GHOSTTY_DIR" "$CAVA_DIR"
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

# 3. Update Cava config (macOS CoreAudio Tap + live theme gradient)
cat > "$CAVA_CONF" <<EOF
[general]
live-config = 1
framerate = 60
autosens = 1
bar_width = 2
bar_spacing = 1

[input]
method = coreaudio
source = tap

[color]
gradient = 1
gradient_count = 4
gradient_color_1 = '$CAVA_G1'
gradient_color_2 = '$CAVA_G2'
gradient_color_3 = '$CAVA_G3'
gradient_color_4 = '$CAVA_G4'
EOF

# 4. Live-update JankyBorders (instant IPC, no restart needed)
if command -v borders >/dev/null 2>&1; then
  borders "active_color=$BORDER_ACTIVE" "inactive_color=$BORDER_INACTIVE" >/dev/null 2>&1 || true
fi

# 5. Reload SketchyBar
if command -v sketchybar >/dev/null 2>&1; then
  sketchybar --reload >/dev/null 2>&1 || true
fi

echo "Switched theme to: $THEME (SketchyBar + JankyBorders + Ghostty + Cava)"
echo "Tip: press Cmd+Shift+, in Ghostty to reload open terminals immediately."
