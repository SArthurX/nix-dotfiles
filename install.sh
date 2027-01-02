#!/usr/bin/env sh
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
USERNAME="${SUDO_USER:-$(id -un)}"
OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Darwin)
    HOSTNAME="$(scutil --get LocalHostName)"
    case "$ARCH" in
      arm64)  SYSTEM="aarch64-darwin" ;;
      x86_64) SYSTEM="x86_64-darwin" ;;
      *) echo "Unsupported macOS arch: $ARCH" >&2; exit 1 ;;
    esac
    ;;
  Linux)
    HOSTNAME="$(hostname -s)"
    case "$ARCH" in
      x86_64)        SYSTEM="x86_64-linux" ;;
      aarch64|arm64) SYSTEM="aarch64-linux" ;;
      *) echo "Unsupported Linux arch: $ARCH" >&2; exit 1 ;;
    esac
    if [ -f /etc/nixos/hardware-configuration.nix ]; then
      cp /etc/nixos/hardware-configuration.nix "$REPO_DIR/hardware-configuration.nix"
    fi
    ;;
  *)
    echo "Unsupported OS: $OS" >&2
    exit 1
    ;;
esac

cat > "$REPO_DIR/host.nix" <<EOF
{
  username = "$USERNAME";
  hostname = "$HOSTNAME";
  system = "$SYSTEM";
}
EOF

echo "Detected host: $USERNAME@$HOSTNAME ($SYSTEM)"

if [ "${1:-}" = "--init-only" ]; then
  exit 0
fi

FLAKE_REF="path:$REPO_DIR#$HOSTNAME"

if [ "$OS" = "Darwin" ]; then
  if command -v darwin-rebuild >/dev/null 2>&1; then
    exec sudo darwin-rebuild switch --flake "$FLAKE_REF"
  else
    exec sudo nix run nix-darwin -- switch --flake "$FLAKE_REF"
  fi
else
  exec sudo nixos-rebuild switch --flake "$FLAKE_REF"
fi
