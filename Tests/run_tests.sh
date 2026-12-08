#!/usr/bin/env bash
set -euo pipefail

BIN="${1:-./build/animation-bridge}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

ADOBE_ROOT="$TMP_DIR/adobe"
PKG_DIR="$TMP_DIR/pkgs"
mkdir -p "$ADOBE_ROOT" "$PKG_DIR"

python3 - "$PKG_DIR" <<'PY'
import json
import os
import sys
import zipfile

out = sys.argv[1]

def write_zip(name, entries):
    path = os.path.join(out, name)
    with zipfile.ZipFile(path, "w") as zf:
        for arcname, content in entries.items():
            zf.writestr(arcname, content)
    return path

write_zip("uxp-v1.ccx", {
    "manifest.json": json.dumps({
        "manifestVersion": 5,
        "id": "com.misterhorse.uxptest",
        "name": "Animation Composer Test",
        "version": "1.0.0",
        "host": {"app": "premierepro", "minVersion": "24.0.0"}
    }),
    "index.html": "<h1>v1</h1>"
})

write_zip("uxp-v2.ccx", {
    "wrapper/manifest.json": json.dumps({
        "manifestVersion": 5,
        "id": "com.misterhorse.uxptest",
        "name": "Animation Composer Test",
        "version": "2.0.0",
        "host": {"app": "PPRO", "minVersion": "25.0.0", "maxVersion": "27.0.0"}
    }),
    "wrapper/index.html": "<h1>v2</h1>"
})

write_zip("uxp-multi.ccx", {
    "manifest.json": json.dumps({
        "manifestVersion": 5,
        "id": "com.example.multi",
        "name": "Multi Host Plugin",
        "version": "1.2.3",
        "host": [
            {"app": "premierepro", "minVersion": "24.0.0"},
            {"app": "PS", "minVersion": "25.0.0"}
        ]
    }),
    "main.js": "console.log('ok');"
})

write_zip("cep-ext.zxp", {
    "CSXS/manifest.xml": """<?xml version="1.0" encoding="UTF-8"?>
<ExtensionManifest Version="7.0" ExtensionBundleId="com.test.cep" ExtensionBundleVersion="3.1.0" ExtensionBundleName="Test CEP Panel">
</ExtensionManifest>
""",
    "index.html": "<p>cep</p>"
})

write_zip("zipslip.ccx", {
    "manifest.json": json.dumps({"id": "com.evil.slip", "name": "Evil", "version": "1.0.0"}),
    "../escaped.txt": "pwned"
})
PY

echo "1. Install UXP v1.0.0..."
OUT1="$("$BIN" --root "$ADOBE_ROOT" --install "$PKG_DIR/uxp-v1.ccx")"
grep -q "Installation Successful" <<<"$OUT1"
! grep -q "status = " <<<"$OUT1"
grep -q '"$localPlugins/External/' "$ADOBE_ROOT/UXP/PluginsInfo/v1/premierepro.json"
test -f "$ADOBE_ROOT/UXP/Plugins/External/com.misterhorse.uxptest_1.0.0/index.html"
python3 - "$ADOBE_ROOT/UXP/PluginsInfo/v1/premierepro.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
assert len(data["plugins"]) == 1
p = data["plugins"][0]
assert p["pluginId"] == "com.misterhorse.uxptest"
assert p["type"] == "UXP"
assert p["host"] == "premierepro"
assert p["status"] == "enabled"
assert p["path"] == "$localPlugins/External/com.misterhorse.uxptest_1.0.0"
PY

echo "2. Upgrade UXP to v2.0.0 (wrapped folder)..."
OUT2="$("$BIN" --root "$ADOBE_ROOT" --install "$PKG_DIR/uxp-v2.ccx")"
grep -q "Installation Successful" <<<"$OUT2"
! grep -q "status = " <<<"$OUT2"
test ! -d "$ADOBE_ROOT/UXP/Plugins/External/com.misterhorse.uxptest_1.0.0"
test -f "$ADOBE_ROOT/UXP/Plugins/External/com.misterhorse.uxptest_2.0.0/index.html"
python3 - "$ADOBE_ROOT/UXP/PluginsInfo/v1/premierepro.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
assert len(data["plugins"]) == 1
p = data["plugins"][0]
assert p["versionString"] == "2.0.0"
assert p["hostMaxVersion"] == "27.0.0"
PY

echo "3. Install multi-host UXP with --scope system..."
OUT3="$("$BIN" --root "$ADOBE_ROOT" --scope system --install "$PKG_DIR/uxp-multi.ccx")"
grep -q "Installation Successful" <<<"$OUT3"
! grep -q "status = " <<<"$OUT3"
python3 - "$ADOBE_ROOT/UXP/PluginsInfo/v1/premierepro.json" "$ADOBE_ROOT/UXP/PluginsInfo/v1/PS.json" <<'PY'
import json, sys
ppro = json.load(open(sys.argv[1]))["plugins"]
ps = json.load(open(sys.argv[2]))["plugins"]
assert len(ppro) == 2
assert len(ps) == 1
assert ps[0]["pluginId"] == "com.example.multi"
assert ps[0]["host"] == "PS"
assert ps[0]["path"] == "$systemPlugins/External/com.example.multi_1.2.3"
PY

echo "4. Install CEP .zxp..."
OUT4="$("$BIN" --root "$ADOBE_ROOT" --install "$PKG_DIR/cep-ext.zxp")"
grep -q "Installation Successful" <<<"$OUT4"
! grep -q "status = " <<<"$OUT4"
test -f "$ADOBE_ROOT/CEP/extensions/com.test.cep/CSXS/manifest.xml"

echo "5. List via --commands..."
OUT5="$("$BIN" --root "$ADOBE_ROOT" --commands "--list all")"
! grep -q "status = " <<<"$OUT5"
grep -q "com.misterhorse.uxptest" <<<"$OUT5"
grep -q "com.example.multi" <<<"$OUT5"
grep -q "com.test.cep" <<<"$OUT5"

echo "6. Remove UXP plugin by ID..."
OUT6="$("$BIN" --root "$ADOBE_ROOT" --remove "com.misterhorse.uxptest")"
grep -q "Removal Successful" <<<"$OUT6"
! grep -q "status = " <<<"$OUT6"
test ! -d "$ADOBE_ROOT/UXP/Plugins/External/com.misterhorse.uxptest_2.0.0"
python3 - "$ADOBE_ROOT/UXP/PluginsInfo/v1/premierepro.json" <<'PY'
import json, sys
ppro = json.load(open(sys.argv[1]))["plugins"]
assert len(ppro) == 1 and ppro[0]["pluginId"] == "com.example.multi"
PY

echo "7. Remove missing plugin returns status = -406..."
set +e
OUT7="$("$BIN" --root "$ADOBE_ROOT" --remove "does-not-exist" 2>/dev/null)"
CODE7=$?
set -e
test "$CODE7" -ne 0
grep -q "status = -406" <<<"$OUT7"

echo "8. Reject zip-slip traversal..."
set +e
OUT8="$("$BIN" --root "$ADOBE_ROOT" --install "$PKG_DIR/zipslip.ccx" 2>/dev/null)"
CODE8=$?
set -e
test "$CODE8" -ne 0
test ! -e "$TMP_DIR/escaped.txt"
test ! -e "$ADOBE_ROOT/escaped.txt"

echo "All 8 Animation Bridge tests passed."
