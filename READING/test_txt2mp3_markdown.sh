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
echo "[1/4] Markdown is read with its structure"
bash "$TXT2MP3" -d notes.md > formatted.log 2>&1
grep -q "Pauses: 4" formatted.log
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

echo "[2/4] -L reads Markdown literally"
bash "$TXT2MP3" -d -L notes.md > literal.log 2>&1
grep -q "Pauses: 0" literal.log
rm -rf "$(sed -n 's/^   Temp files kept at: //p' literal.log)"

cat > story.txt <<'TXT'
Mr. Smith left; she stayed — for a while... "Really?" she asked. Yes.
[[PAUSE 900]]
TXT
echo "[3/4] Plain text gets pauses at its punctuation"
bash "$TXT2MP3" -d story.txt > paced.log 2>&1
grep -q "Pauses: 4" paced.log
PACED=$(sed -n 's/^   Temp files kept at: //p' paced.log)/paced_speech.txt
diff - "$PACED" <<'TXT'
Mr. Smith left;
[[PAUSE 150]]
she stayed
[[PAUSE 200]]
for a while...
[[PAUSE 350]]
"Really?" she asked.
[[PAUSE 200]]
Yes.
[ [PAUSE 900]]
TXT
rm -rf "$(dirname "$PACED")"

echo "[4/4] -P reads plain text without them"
bash "$TXT2MP3" -d -P story.txt > unpaced.log 2>&1
grep -q "Pauses: 1" unpaced.log
rm -rf "$(sed -n 's/^   Temp files kept at: //p' unpaced.log)"
echo PASS
