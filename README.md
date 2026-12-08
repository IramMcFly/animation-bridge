# Animation Bridge

Lightweight native macOS CLI and `UnifiedPluginInstallerAgent` (UPIA) bridge for installing Adobe UXP (`.ccx`) and CEP (`.zxp`) plugins—including Mister Horse Premiere/Animation Composer—without Adobe Creative Cloud Desktop.

## How it works

Tools like Mister Horse Product Manager invoke Adobe's UPIA binary at:

```
/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app/Contents/macOS/UnifiedPluginInstallerAgent
```

Animation Bridge installs a native Swift `.app` shim at that exact path, safely extracts `.ccx` / `.zxp` archives (with zip-slip and symlink escape validation), places plugin files into Adobe's `UXP/Plugins/External` or `CEP/extensions` directories, and updates `UXP/PluginsInfo/v1/*.json`.

## Build & Test

```bash
make build
make test
```

## Install / Uninstall the UPIA Bridge

Requires `sudo` to write into `/Library/Application Support/Adobe/...` and `/usr/local/bin/animation-bridge`:

```bash
sudo make install
animation-bridge bridge status
```

To remove the bridge (only removes if `Info.plist` matches `com.animationbridge.upia`):

```bash
sudo make uninstall
```

## Standalone CLI Usage

```bash
animation-bridge --install /path/to/plugin.ccx
animation-bridge --install /path/to/extension.zxp
animation-bridge --list all
animation-bridge --remove com.example.plugin
animation-bridge --commands "--install /path/to/plugin.ccx"
```

Options:
- `--scope user|system`: Target `~/Library/Application Support/Adobe` (`$localPlugins`) or `/Library/Application Support/Adobe` (`$systemPlugins`). Defaults to `system` when running as root, `user` otherwise.
- `--root <dir>`: Override the Adobe base directory (useful for testing).

## Notes

- Logs are written best-effort to `~/Library/Logs/AnimationBridge/bridge.log`.
- If Premiere Pro does not show an unsigned sideloaded UXP plugin, enable **Developer Mode** in Premiere Pro's Plugin preferences.
