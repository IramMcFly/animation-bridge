<h1 align="center">Animation Bridge</h1>

<p align="center">
  <em>Install it once. Forget it. Mister Horse handles everything else.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%20(Apple%20Silicon%20%26%20Intel)-111111?style=flat-square" alt="macOS">
  <img src="https://img.shields.io/badge/swift-zero%20dependencies-111111?style=flat-square" alt="Swift zero dependencies">
  <img src="https://img.shields.io/badge/packages-.ccx%20(UXP)%20%2B%20.zxp%20(CEP)-111111?style=flat-square" alt="CCX and ZXP">
  <img src="https://img.shields.io/badge/AI%20agents-AGENTS.md%20%2B%20llms.txt-111111?style=flat-square" alt="AI agent ready">
  <img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license">
</p>

---

**You never use Animation Bridge yourself.** You install it once on your Mac, and **Mister Horse Product Manager** uses it automatically in the background whenever you install or update **Premiere Composer / Animation Composer**—without needing Adobe Creative Cloud Desktop.

**Before:** Mister Horse fails or gets stuck on old CEP builds because Creative Cloud's `UnifiedPluginInstallerAgent` (UPIA) is missing or incompatible.  
**After:** One ~200 KB native Swift binary sits in Adobe's UPIA slot. Mister Horse installs and updates normally, and Premiere Pro loads the latest UXP plugin.

---

## Install (2 easy ways)

### Option A — Let your AI agent do everything

Copy this prompt into **Antigravity, Claude Code, Cursor, Codex, Gemini CLI, or Windsurf**:

> Install https://github.com/IramMcFly/animation-bridge on my Mac so Mister Horse Product Manager can install Premiere Composer without Creative Cloud.

This repository ships [`AGENTS.md`](AGENTS.md) and [`llms.txt`](llms.txt), so any AI agent immediately knows how to install, verify, and troubleshoot the setup for you.

### Option B — One line in Terminal (zero prerequisites)

No `git` or Xcode tools needed. Downloads the verified Universal Binary (`arm64` + `x86_64`) from [GitHub Releases](https://github.com/IramMcFly/animation-bridge/releases), checks `SHA256SUMS.txt`, and installs the shim:

```bash
curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash
```

---

## What you do next (that's it)

1. Open **Mister Horse Product Manager** and click **Install** or **Update** on Premiere Composer / Animation Composer.
2. Open **Premiere Pro** and use your plugins normally.

You do not need to open Terminal or run `animation-bridge` again.

---

## How It Works

```text
Mister Horse Product Manager (automatic background call)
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

- **Drop-in UPIA contract:** Matches Adobe's CLI flags (`--install`, `--remove`, `--list`, `--commands`) and stdout expectations (`Installation Successful ...` / `Removal Successful ...` with no `status =` line on success; `status = -406` when removing a missing plugin).
- **Clean upgrades:** Installing a newer UXP version removes prior `<id>_*` folders in `Plugins/External` and replaces the plugin's entry in `PluginsInfo/v1/<host>.json`.
- **Scopes:** Targets `~/Library/Application Support/Adobe` (`$localPlugins`) for normal user invocations, or `/Library/Application Support/Adobe` (`$systemPlugins`) when running as root or with `--scope system`.

---

## Safety & Guarantees

- **Zip-slip protection:** Inspects every archive entry with `unzip -Z1` before extracting; rejects absolute paths, NUL bytes, and `..` traversal.
- **Symlink escape protection:** Resolves every symlink inside staging and rejects targets outside the staging root.
- **Atomic writes:** Updates `PluginsInfo/v1/*.json` via temporary file + `replaceItemAt`. Corrupt JSON files are backed up (`.bak.<timestamp>`) instead of silently discarded.
- **Safe uninstall:** `bridge uninstall` checks `CFBundleIdentifier == com.animationbridge.upia` in `Info.plist` and refuses to delete an official Adobe UPIA bundle.

---

## Troubleshooting

- **Verify the bridge is active:** `animation-bridge bridge status`
- **Check invocation logs:** Every background call from Mister Horse is logged to `~/Library/Logs/AnimationBridge/bridge.log`.
- **Plugin installed but hidden in Premiere Pro:** Enable **Developer Mode** in Premiere Pro (`Settings > Plugins > Enable Developer Mode`) if an unsigned sideloaded `.ccx` plugin is blocked by host signature policy.

---

<details>
<summary>Optional: Manual CLI (only if you want to install other .ccx / .zxp plugins yourself)</summary>

You **do not** need these commands for Mister Horse. They exist if you want to sideload third-party `.ccx` or `.zxp` plugins directly:

| Command | Purpose |
|---------|---------|
| `animation-bridge --install <pkg.ccx\|pkg.zxp>` | Unpack and register a UXP or CEP plugin |
| `animation-bridge --remove <id\|name\|pkg>` | Uninstall plugin files and registry entries |
| `animation-bridge --list [all\|<host>]` | List installed UXP and CEP plugins |
| `animation-bridge --commands "<args>"` | Execute quoted UPIA subcommand string |
| `animation-bridge bridge status` | Print shim state, symlink, and plugin counts |
| `sudo animation-bridge bridge uninstall` | Remove Animation Bridge shim safely |

Options: `--scope user|system` and `--root <dir>`.

Supported UXP hosts (`manifest.json` `host.app` -> `PluginsInfo/v1/*.json`): `premierepro`/`ppro`/`pr` -> `premierepro.json`, `ps`/`phsp` -> `PS.json`, `aeft`/`ae` -> `aftereffects.json`, `id`/`idsn` -> `ID.json`, `ilst` -> `ILST.json`, `xd` -> `XD.json`.

</details>

<details>
<summary>For maintainers: Build from source &amp; publish a GitHub Release</summary>

Build locally (requires Xcode Command Line Tools):

```bash
git clone https://github.com/IramMcFly/animation-bridge.git animation-bridge
cd animation-bridge
make build && make test
sudo ./build/animation-bridge bridge install
```

Publish a new Universal Binary (`arm64` + `x86_64`) release via [`.github/workflows/release.yml`](.github/workflows/release.yml):

```bash
git tag -a v1.0.1 -m "Release v1.0.1"
git push origin v1.0.1
```

</details>
