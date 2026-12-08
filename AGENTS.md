# AGENTS.md — Instructions for AI Coding Agents

This file gives AI agents (Antigravity, Claude Code, Cursor, Codex, Gemini CLI, Windsurf) the exact steps to install, verify, and troubleshoot **Animation Bridge** on a user's Mac.

## What Animation Bridge does

- Installs a native macOS `UnifiedPluginInstallerAgent.app` (UPIA) shim at:
  `/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app`
- Allows **Mister Horse Product Manager** (and other Adobe UXP/CEP installers) to install and update plugins like **Premiere Composer / Animation Composer** without Adobe Creative Cloud Desktop.
- **Important UX note:** The user does **not** run `animation-bridge` themselves after setup. Once installed, Mister Horse Product Manager calls the shim automatically in the background.

## Fast zero-prerequisite installation (recommended)

Requires macOS (`Darwin`). No Xcode Command Line Tools or `git` needed — `install.sh` downloads the verified Universal Binary (`arm64` + `x86_64`) from GitHub Releases and checks `SHA256SUMS.txt`.

1. Run the installer (`sudo` is required once to write into `/Library/Application Support/Adobe/...` and `/usr/local/bin/animation-bridge`):
   ```bash
   curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash
   ```
   *(If `sudo` requires interactive password entry from the user, ask them to run it or authorize it.)*
2. Verify installation (must succeed with `installed` and `executable: true`):
   ```bash
   animation-bridge bridge status
   ```
3. Tell the user what to do next:
   - Open **Mister Horse Product Manager** and click **Install** or **Update** on Premiere Composer / Animation Composer.
   - Open **Adobe Premiere Pro**. They do not need to open Animation Bridge again.

## Building from source (only if modifying Swift code)

```bash
make build
make test
sudo ./build/animation-bridge bridge install
```

## Troubleshooting

- **Check invocation log** (every call from Mister Horse is recorded here):
  ```bash
  cat ~/Library/Logs/AnimationBridge/bridge.log
  ```
- **List installed UXP & CEP plugins** seen by the shim:
  ```bash
  animation-bridge --list all
  ```
- **Inspect Premiere Pro UXP registry**:
  ```bash
  cat "$HOME/Library/Application Support/Adobe/UXP/PluginsInfo/v1/premierepro.json"
  ```
- **Plugin installed but hidden inside Premiere Pro**:
  Tell the user to enable **Developer Mode** in Premiere Pro (`Settings > Plugins > Enable Developer Mode`) if an unsigned third-party `.ccx` plugin is filtered by host signature policy.
- **Safe uninstall** (only removes the bundle if `CFBundleIdentifier == com.animationbridge.upia`):
  ```bash
  sudo animation-bridge bridge uninstall
  ```

## Source map

- `Sources/Installer.swift`: safe zip-slip/symlink-validated `.ccx`/`.zxp` unpacker, UXP `PluginsInfo/v1/*.json` atomic writer, CEP deployment, bridge install/uninstall/status
- `Sources/main.swift`: UPIA CLI dispatcher (`--install`, `--remove`, `--list`, `--commands`, `bridge`) and invocation logger
- `Tests/run_tests.sh`: 8 automated end-to-end tests using a temporary `--root`
- `install.sh`: macOS Universal Binary downloader + SHA-256 verifier (or local source builder)
- `.github/workflows/release.yml`: builds `arm64` + `x86_64` Universal Binary and publishes GitHub Releases on `v*` tags
