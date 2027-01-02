# Cross-Platform Nix Dotfiles (macOS & NixOS)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Single-branch declarative configuration for **macOS (`nix-darwin`)** and **NixOS** powered by Nix Flakes + Home Manager, with instant full-system live theme switching.

## Stack

- **Shared Across macOS & NixOS**:
  - **Workflow & Shell**: `tmux` (transparent capsule status bar) + `sesh` (floating session picker), `zsh` + `Powerlevel10k`
  - **Editor**: `Neovim` (AstroNvim v7 + Mason auto-installed LSPs)
  - **CLI Suite**: `fastfetch` (responsive Braille HUD), `cava` (CoreAudio tap on macOS / PipeWire on NixOS), `zoxide`, `eza`, `atuin`, `delta`, `fzf`, `ripgrep`, `fd`, `lazygit`, `yazi`, `btop`
  - **Font**: `MesloLGS NF`
- **macOS (`modules/darwin.nix`)**: `Ghostty` (frosted glass + GLSL cursor smear shader), `SketchyBar` (SbarLua floating islands + interactive HUD popups), `JankyBorders`, `yabai` + `skhd`, `sketchybar-app-font`
- **NixOS (`modules/nixos.nix`)**: `Kitty`, `Hyprland`, `rofi`, `waybar`, `dunst`, `awww`, `wl-clipboard`, `grim`, `slurp`, `pavucontrol`, `networkmanagerapplet`, PipeWire

## Quick Start (macOS or NixOS)

1. Install Nix with flakes enabled (or boot into NixOS).
2. Clone this repository to `~/.config/nix-darwin` and run the installer:
   ```bash
   git clone https://github.com/SArthurX/nix-dotfiles.git ~/.config/nix-darwin
   ~/.config/nix-darwin/install.sh
   ```
   `install.sh` automatically detects your OS (`Darwin` vs `Linux`), username, hostname, and architecture, generates a gitignored `host.nix` (and copies `/etc/nixos/hardware-configuration.nix` on NixOS), switches to the appropriate `nix-darwin` or `NixOS` configuration, and initializes the default `cyberpunk` theme.

   After the initial setup, use `nix-re` (or `darwin-re`) to rebuild and apply changes.

## Instant Theme Switching (No Rebuild Needed)

Click the Apple icon on SketchyBar (macOS) or run:

```bash
theme cyberpunk   # Cyberpunk 2077 (neon pink / electric cyan / cyber yellow)
theme tokyo       # Tokyo Night (electric blue / neon purple)
theme passion     # Crimson Heat (coral red / molten amber)
theme catppuccin  # Catppuccin Macchiato (mauve / blue)
```

Updates **SketchyBar, JankyBorders, Ghostty (including cursor trail shader colors), Cava, Fastfetch, and Tmux** simultaneously. Press `Cmd+Shift+,` in open Ghostty windows to reload immediately.

## Key Shortcuts & Aliases

- `nix-re` / `darwin-re` — Rebuild and switch system configuration
- `ff` — Responsive Fastfetch HUD (auto-runs on new Ghostty windows)
- `s` — Launch `sesh` floating session picker into `tmux`
- Inside `tmux` (prefix `Ctrl+a`): `|` / `-` split panes, `h/j/k/l` navigate panes, `T` open `sesh`, `g` open floating `lazygit`, `d` detach
- `Ctrl+R` — Atuin shell history search (run `atuin import auto` once to import existing `~/.zsh_history`)

## Manual macOS Permissions

- **`cava` system audio capture**: **System Settings → Privacy & Security → Screen & System Audio Recording → System Audio Recording Only** → enable **Ghostty**.
- **`yabai` / `skhd`** (once supported on your macOS version): **System Settings → Privacy & Security → Accessibility** → add the respective binaries.

## License

This project is licensed under the [MIT License](LICENSE).
