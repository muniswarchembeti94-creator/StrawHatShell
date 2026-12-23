#!/usr/bin/env sh
set -eu

img=${1:-}
[ -n "$img" ] || { echo "Usage: set.sh <image>" >&2; exit 1; }
[ -f "$img" ] || { echo "Image not found: $img" >&2; exit 1; }

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
palette="$dir/../wallpaper-theme.json"
manga="$HOME/wallpapers/🎈.jpeg"

if [ "$(realpath -- "$img")" = "$(realpath -- "$manga")" ]; then
    cat > "$palette" <<'JSON'
{
  "name": "Wallpaper",
  "family": "Grayscale",
  "bgBase": "#101010",
  "bgSurface": "#1b1b1b",
  "bgHover": "#262626",
  "bgSelected": "#333333",
  "bgBorder": "#484848",
  "textPrimary": "#f2f2f2",
  "textSecondary": "#cccccc",
  "textMuted": "#999999",
  "accentPrimary": "#e6e6e6",
  "accentCyan": "#bdbdbd",
  "accentGreen": "#d6d6d6",
  "accentOrange": "#aaaaaa",
  "accentRed": "#f0f0f0"
}
JSON
    exit 0
fi

cd "$dir/matugen"
matugen image "$img" \
    -c "$dir/matugen/config.toml" \
    -m dark \
    -t scheme-content \
    --source-color-index 0 \
    -q
