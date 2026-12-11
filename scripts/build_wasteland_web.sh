#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"
DEST_DIR="${WASTELAND_WEB_OUT_DIR:-$ROOT/play}"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/wasteland-web.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

mkdir -p "$TMP_ROOT/scenes" "$TMP_ROOT/scripts/wasteland" "$TMP_ROOT/assets/wasteland" "$TMP_ROOT/web" "$TMP_ROOT/play"
cp "$ROOT/scenes/wasteland.tscn" "$TMP_ROOT/scenes/"
if [[ -f "$ROOT/scenes/wasteland.tscn.uid" ]]; then cp "$ROOT/scenes/wasteland.tscn.uid" "$TMP_ROOT/scenes/"; fi
cp "$ROOT/scripts/wasteland/main.gd" "$TMP_ROOT/scripts/wasteland/"
if [[ -f "$ROOT/scripts/wasteland/main.gd.uid" ]]; then cp "$ROOT/scripts/wasteland/main.gd.uid" "$TMP_ROOT/scripts/wasteland/"; fi
cp "$ROOT/scripts/wasteland/sfx_pool.gd" "$TMP_ROOT/scripts/wasteland/"
if [[ -f "$ROOT/scripts/wasteland/sfx_pool.gd.uid" ]]; then cp "$ROOT/scripts/wasteland/sfx_pool.gd.uid" "$TMP_ROOT/scripts/wasteland/"; fi
for asset_dir in runtime audio fonts cards; do
  cp -a "$ROOT/assets/wasteland/$asset_dir" "$TMP_ROOT/assets/wasteland/"
done
cp "$ROOT/assets/wasteland/favicon.png" "$TMP_ROOT/assets/wasteland/"
cp "$ROOT/web/loading.html" "$TMP_ROOT/web/"

cat > "$TMP_ROOT/project.godot" <<'EOF'
config_version=5

[application]
config/name="Wasteland Wardens"
run/main_scene="res://scenes/wasteland.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
config/icon="res://assets/wasteland/favicon.png"

[autoload]
Sfx="*res://scripts/wasteland/sfx_pool.gd"

[audio]
general/default_playback_type=1

[display]
window/size/viewport_width=720
window/size/viewport_height=1560
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"
window/handheld/orientation=1

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
EOF

cat > "$TMP_ROOT/export_presets.cfg" <<'EOF'
[preset.0]
name="Web"
platform="Web"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="scenes"
export_files=PackedStringArray("res://scenes/wasteland.tscn")
include_filter="assets/wasteland/runtime/**,assets/wasteland/audio/**,assets/wasteland/fonts/**,assets/wasteland/cards/**,assets/wasteland/favicon.png"
exclude_filter=""
export_path="play/index.html"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]
custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=true
html/custom_html_shell="res://web/loading.html"
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=false
EOF

if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "Godot executable not found: $GODOT_BIN" >&2
  exit 127
fi
"$GODOT_BIN" --headless --path "$TMP_ROOT" --editor --import
"$GODOT_BIN" --headless --path "$TMP_ROOT" --export-release Web "$TMP_ROOT/play/index.html"
python3 - "$TMP_ROOT/play/index.html" <<'PY'
from pathlib import Path
import sys

html_path = Path(sys.argv[1])
html_path.write_text(html_path.read_text(encoding="utf-8").rstrip() + "\n", encoding="utf-8")
PY
mkdir -p "$DEST_DIR"
cp -a "$TMP_ROOT/play/." "$DEST_DIR/"
echo "Wasteland Web export written to: $DEST_DIR"
du -sh "$DEST_DIR"
