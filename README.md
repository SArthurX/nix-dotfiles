# nix-darwin Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Declarative macOS (Apple Silicon) development environment and rice managed with `nix-darwin` + `home-manager`, featuring instant full-system live theme switching without rebuilding Nix.

## Stack

- **Status Bar & Window Borders**: `SketchyBar` (SbarLua floating islands with interactive calendar, system telemetry, network, battery, audio, and media HUD popups), `JankyBorders` (gradient active window borders), `yabai` + `skhd`
- **Terminal & Workflow**: `Ghostty` (frosted glass + custom GLSL cursor smear shader), `tmux` (transparent capsule status bar) + `sesh` (floating session picker), `zsh` + `Powerlevel10k`
- **Editor**: `Neovim` (AstroNvim v7 + Mason auto-installed LSPs)
- **CLI Suite**: `fastfetch` (responsive Braille HUD), `cava` (CoreAudio tap audio spectrum), `zoxide`, `eza`, `atuin`, `delta`, `fzf`, `ripgrep`, `fd`, `lazygit`, `yazi`, `btop`
- **Fonts**: `MesloLGS NF` and `sketchybar-app-font` (installed automatically via Nix)

## Quick Start (Fresh Mac)

1. Install Nix with flakes enabled.
2. Clone this repository to `~/.config/nix-darwin`:
   ```bash
   git clone -b nix-darwin https://github.com/SArthurX/nix-dotfiles.git ~/.config/nix-darwin
   ```
3. Copy the host template and edit `host.nix` to match your macOS username and `LocalHostName` (`scutil --get LocalHostName`):
   ```bash
   cp host.nix.example host.nix
   ```
   ```nix
   {
     username = "your-user";
     hostname = "your-host";
     system = "aarch64-darwin";
   }
   ```
   *(Note: `host.nix` is gitignored so your personal username/hostname stays local.)*
4. Build and activate using `path:` so Nix includes your gitignored `host.nix` (first run automatically initializes the default `cyberpunk` theme files):
   ```bash
   sudo nix run nix-darwin -- switch --flake path:$HOME/.config/nix-darwin
   ```
   After the initial bootstrap, use `darwin-re` to rebuild and apply changes.

## Instant Theme Switching (No Rebuild Needed)

Click the Apple icon on the top-left of SketchyBar, or run:

```bash
theme cyberpunk   # Cyberpunk 2077 (neon pink / electric cyan / cyber yellow)
theme tokyo       # Tokyo Night (electric blue / neon purple)
theme passion     # Crimson Heat (coral red / molten amber)
theme catppuccin  # Catppuccin Macchiato (mauve / blue)
```

Updates **SketchyBar, JankyBorders, Ghostty (including cursor trail shader colors), Cava, Fastfetch, and Tmux** simultaneously. Press `Cmd+Shift+,` in open Ghostty windows to reload immediately.

## Key Shortcuts & Aliases

- `darwin-re` — Rebuild and switch `nix-darwin` configuration
- `ff` — Responsive Fastfetch HUD (auto-runs on new Ghostty windows)
- `s` — Launch `sesh` floating session picker into `tmux`
- Inside `tmux` (prefix `Ctrl+a`): `|` / `-` split panes, `h/j/k/l` navigate panes, `T` open `sesh`, `g` open floating `lazygit`, `d` detach
- `Ctrl+R` — Atuin shell history search (run `atuin import auto` once to import existing `~/.zsh_history`)

## Manual macOS Permissions

- **`cava` system audio capture**: **System Settings → Privacy & Security → Screen & System Audio Recording → System Audio Recording Only** → enable **Ghostty**.
- **`yabai` / `skhd`** (once supported on your macOS version): **System Settings → Privacy & Security → Accessibility** → add the respective binaries.

## License

This project is licensed under the [MIT License](LICENSE).
