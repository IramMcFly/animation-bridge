<h1 align="center">Animation Bridge</h1>

<p align="center">
  <em>No Creative Cloud. One native binary. Your plugins install.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%20(Apple%20Silicon%20%26%20Intel)-111111?style=flat-square" alt="macOS">
  <img src="https://img.shields.io/badge/swift-zero%20dependencies-111111?style=flat-square" alt="Swift zero dependencies">
  <img src="https://img.shields.io/badge/packages-.ccx%20(UXP)%20%2B%20.zxp%20(CEP)-111111?style=flat-square" alt="CCX and ZXP">
  <img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license">
</p>

---

Third-party plugin managers—like **Mister Horse Product Manager**—do not unpack `.ccx` UXP packages themselves. They shell out to Adobe's `UnifiedPluginInstallerAgent` (UPIA), which only ships inside Adobe Creative Cloud Desktop. When Creative Cloud is missing, broken, or incompatible with your Mac, plugin updates fail and Premiere Pro stays stuck on legacy CEP builds.

**Animation Bridge** replaces that missing link with a ~200 KB native Swift `.app` shim and CLI. Zero runtimes. Zero Creative Cloud bloat.

**Before:** Creative Cloud Desktop required just to unzip a `.ccx` and write one JSON entry.  
**After:** One compiled Swift binary handles UPIA calls transparently and installs any `.ccx` or `.zxp` package.

---

## Quick Install (macOS)

Zero prerequisites (`git` and Xcode Command Line Tools are not required). Downloads the verified Universal Binary (`arm64` + `x86_64`) from [GitHub Releases](https://github.com/IramMcFly/animation-bridge/releases):

```bash
curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash
```

<details>
<summary>Build from source &amp; clean uninstall</summary>

Requires Xcode Command Line Tools (`xcode-select --install`):

```bash
git clone https://github.com/IramMcFly/animation-bridge.git animation-bridge
cd animation-bridge
./install.sh
```

Or manually:

```bash
make build
make test
sudo ./build/animation-bridge bridge install
animation-bridge bridge status
```

To remove the shim (only deletes if `CFBundleIdentifier` matches `com.animationbridge.upia`):

```bash
sudo make uninstall
```

</details>

---

## Publishing a Release

GitHub Actions ([`.github/workflows/release.yml`](.github/workflows/release.yml)) automatically builds the `arm64` + `x86_64` Universal Binary, runs all 8 tests, and attaches `animation-bridge-macos-universal.tar.gz` + `SHA256SUMS.txt` whenever you push a version tag:

```bash
git tag -a v1.0.1 -m "Release v1.0.1"
git push origin v1.0.1
```

---

## How It Works

```text
Mister Horse Product Manager / CLI
        │
        ▼
/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/
  UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app/Contents/macOS/UnifiedPluginInstallerAgent
        │
        ├─► Pre-extract check (unzip -Z1): reject "..", "/", NUL
        ├─► Unpack + symlink escape check
        │
        ├─► UXP (.ccx, manifest.json)
        │     ├─► <AdobeRoot>/UXP/Plugins/External/<id>_<version>
        │     └─► <AdobeRoot>/UXP/PluginsInfo/v1/<host>.json  (atomic UTF-8 write)
        │
        └─► CEP (.zxp, CSXS/manifest.xml)
              └─► <AdobeRoot>/CEP/extensions/<bundleId>
```

### Key Details

- **Drop-in UPIA contract:** Matches Adobe's CLI flags (`--install`, `--remove`, `--list`, `--commands`) and stdout expectations (`Installation Successful ...` / `Removal Successful ...` with no `status =` line on success; `status = -406` when removing a missing plugin).
- **Clean upgrades:** Installing a newer UXP version removes prior `<id>_*` folders in `Plugins/External` and replaces the plugin's entry in `PluginsInfo/v1/<host>.json`.
- **Scopes:** Targets `~/Library/Application Support/Adobe` (`$localPlugins`) for normal user invocations, or `/Library/Application Support/Adobe` (`$systemPlugins`) when running as root or with `--scope system`.

---

## CLI Reference

| Command | Purpose |
|---------|---------|
| `animation-bridge --install <pkg.ccx\|pkg.zxp>` | Unpack and register a UXP or CEP plugin |
| `animation-bridge --remove <id\|name\|pkg>` | Uninstall plugin files and registry entries |
| `animation-bridge --list [all\|<host>]` | List installed UXP and CEP plugins |
| `animation-bridge --commands "<args>"` | Execute quoted UPIA subcommand string |
| `animation-bridge bridge install` | Install UPIA `.app` shim and `/usr/local/bin` link |
| `animation-bridge bridge uninstall` | Remove Animation Bridge shim safely |
| `animation-bridge bridge status` | Print shim state, symlink, and plugin counts |

### Flags

| Flag | Effect |
|------|--------|
| `--scope user\|system` | Force `$localPlugins` (`~/Library/...`) or `$systemPlugins` (`/Library/...`) |
| `--root <dir>` | Override Adobe base directory (used by self-tests) |

### Supported UXP Host Mappings

| Manifest `host.app` | Registry JSON |
|---------------------|---------------|
| `premierepro`, `ppro`, `pr`, `premiere` | `premierepro.json` |
| `ps`, `phsp`, `photoshop` | `PS.json` |
| `aeft`, `ae`, `aftereffects` | `aftereffects.json` |
| `id`, `idsn`, `indesign` | `ID.json` |
| `ilst`, `illustrator` | `ILST.json` |
| `xd` | `XD.json` |

---

## Safety & Guarantees

- **Zip-slip protection:** Inspects every archive entry with `unzip -Z1` before extracting; rejects absolute paths, NUL bytes, and `..` traversal.
- **Symlink escape protection:** Resolves every symlink inside staging and rejects targets outside the staging root.
- **Atomic writes:** Updates `PluginsInfo/v1/*.json` via temporary file + `replaceItemAt`. Corrupt JSON files are backed up (`.bak.<timestamp>`) instead of silently discarded.
- **Safe uninstall:** `bridge uninstall` checks `CFBundleIdentifier == com.animationbridge.upia` in `Info.plist` and refuses to delete an official Adobe UPIA bundle.

---

## Troubleshooting

- **Check invocation logs:** Every call is logged best-effort to `~/Library/Logs/AnimationBridge/bridge.log`.
- **Verify shim & plugins:** Run `animation-bridge bridge status` and `animation-bridge --list all`.
- **Plugin does not appear in Premiere Pro:** Enable **Developer Mode** in Premiere Pro (`Settings > Plugins > Enable Developer Mode`) if an unsigned sideloaded `.ccx` plugin is blocked by host signature policy.
