#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
TXT2MP3="$SCRIPT_DIR/txt2mp3"
WORKDIR=$(mktemp -d)
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT

cat > "$WORKDIR/notes.md" <<'MD'
# Title

A paragraph with *emphasis* and a [link](https://example.com/page).

- An item
MD

cd "$WORKDIR"
echo "[1/2] Markdown is read with its structure"
bash "$TXT2MP3" -d notes.md > formatted.log 2>&1
grep -q "Markdown pauses: 4" formatted.log
SPEECH=$(sed -n 's/^   Temp files kept at: //p' formatted.log)/markdown_speech.txt
diff - "$SPEECH" <<'TXT'
[[PAUSE 900]]
Title
[[PAUSE 300]]
A paragraph with emphasis and a link.
[[PAUSE 400]]
An item
[[PAUSE 250]]
TXT
rm -rf "$(dirname "$SPEECH")"

echo "[2/2] -L reads Markdown literally"
bash "$TXT2MP3" -d -L notes.md > literal.log 2>&1
grep -q "Markdown pauses: 0" literal.log
rm -rf "$(sed -n 's/^   Temp files kept at: //p' literal.log)"
echo PASS
