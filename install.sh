#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: Animation Bridge only supports macOS." >&2
  exit 1
fi

RELEASE_BASE="https://github.com/IramMcFly/animation-bridge/releases/latest/download"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"
PREBUILT=0
SKIP_TESTS=0

for arg in "$@"; do
  case "$arg" in
    --prebuilt) PREBUILT=1 ;;
    --skip-tests) SKIP_TESTS=1 ;;
  esac
done

if [[ "$PREBUILT" -eq 0 && -f "$SCRIPT_DIR/Sources/main.swift" ]]; then
  if ! command -v swiftc >/dev/null 2>&1; then
    echo "Error: Swift compiler not found. Install Xcode Command Line Tools or pass --prebuilt:" >&2
    echo "  xcode-select --install" >&2
    exit 1
  fi
  cd "$SCRIPT_DIR"
  echo "Building Animation Bridge from source..."
  make build
  if [[ "$SKIP_TESTS" -eq 0 ]]; then
    echo "Running self-tests..."
    make test
  fi
  echo "Installing UnifiedPluginInstallerAgent shim (sudo required)..."
  sudo ./build/animation-bridge bridge install
else
  for tool in curl tar shasum; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "Error: required macOS tool not found: $tool" >&2
      exit 1
    fi
  done

  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  echo "Downloading Animation Bridge Universal Binary..."
  curl -fsSL "$RELEASE_BASE/animation-bridge-macos-universal.tar.gz" -o "$TMP_DIR/animation-bridge-macos-universal.tar.gz"
  curl -fsSL "$RELEASE_BASE/SHA256SUMS.txt" -o "$TMP_DIR/SHA256SUMS.txt"

  echo "Verifying SHA-256 checksum..."
  (cd "$TMP_DIR" && shasum -a 256 -c SHA256SUMS.txt)

  tar -xzf "$TMP_DIR/animation-bridge-macos-universal.tar.gz" -C "$TMP_DIR"
  chmod +x "$TMP_DIR/animation-bridge"

  echo "Installing UnifiedPluginInstallerAgent shim (sudo required)..."
  sudo "$TMP_DIR/animation-bridge" bridge install
fi

echo ""
animation-bridge bridge status
