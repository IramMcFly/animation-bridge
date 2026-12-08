#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: Animation Bridge only supports macOS." >&2
  exit 1
fi

if ! command -v swiftc >/dev/null 2>&1; then
  echo "Error: Swift compiler not found. Install Xcode Command Line Tools first:" >&2
  echo "  xcode-select --install" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Building Animation Bridge..."
make build

if [[ "${1:-}" != "--skip-tests" ]]; then
  echo "Running self-tests..."
  make test
fi

echo "Installing UnifiedPluginInstallerAgent shim (sudo required)..."
sudo ./build/animation-bridge bridge install

echo ""
animation-bridge bridge status
