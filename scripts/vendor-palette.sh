#!/usr/bin/env bash
# Copies the enterprise-R palette from a branding release zip into
# media/palette.css, unedited, checked against the zip's MANIFEST. Only the
# palette: the preview uses none of Dark-R's fonts, elements or r- classes,
# and the W menu follows the IDE. Its MANIFEST line, on its media/ path, is
# written to media/MANIFEST, so `sha256sum -c media/MANIFEST` checks it.
#
#   scripts/vendor-palette.sh path/to/assets.zip
set -euo pipefail

if [ $# -ne 1 ]; then
  sed -n '8p' "$0" >&2
  exit 2
fi
zip=$1
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

python3 -m zipfile -e "$zip" "$tmp"
line=$(grep '  palette/palette\.css$' "$tmp/MANIFEST")
(cd "$tmp" && echo "$line" | sha256sum --quiet --strict -c)
cp "$tmp/palette/palette.css" "$here/media/palette.css"
echo "${line/palette\//media/}" > "$here/media/MANIFEST"
(cd "$here" && sha256sum --quiet --strict -c media/MANIFEST)
