#!/usr/bin/env sh
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
USERNAME="${SUDO_USER:-$(id -un)}"
HOSTNAME="$(scutil --get LocalHostName)"

case "$(uname -m)" in
  arm64)  SYSTEM="aarch64-darwin" ;;
  x86_64) SYSTEM="x86_64-darwin" ;;
  *)
    echo "Unsupported architecture: $(uname -m)" >&2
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

if command -v darwin-rebuild >/dev/null 2>&1; then
  exec sudo darwin-rebuild switch --flake "$FLAKE_REF"
else
  exec sudo nix run nix-darwin -- switch --flake "$FLAKE_REF"
fi
