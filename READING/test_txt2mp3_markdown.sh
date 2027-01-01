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
echo "[1/6] Markdown is read with its structure"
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

echo "[2/6] -L reads Markdown literally"
bash "$TXT2MP3" -d -L notes.md > literal.log 2>&1
grep -q "Pauses: 0" literal.log
rm -rf "$(sed -n 's/^   Temp files kept at: //p' literal.log)"

cat > story.txt <<'TXT'
Mr. Smith left; she stayed — for a while... "Really?" she asked. Yes.
[[PAUSE 900]]
TXT
echo "[3/6] Plain text gets pauses at its punctuation"
bash "$TXT2MP3" -d story.txt > paced.log 2>&1
grep -q "Pauses: 4" paced.log
PACED=$(sed -n 's/^   Temp files kept at: //p' paced.log)/paced_speech.txt
diff - "$PACED" <<'TXT'
Mister Smith left;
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

echo "[4/6] -P reads plain text without them"
bash "$TXT2MP3" -d -P story.txt > unpaced.log 2>&1
grep -q "Pauses: 1" unpaced.log
rm -rf "$(sed -n 's/^   Temp files kept at: //p' unpaced.log)"

cat > names.txt <<'TXT'
We flew to St. Thomas and lived on Elm St. near Dr. Smith on Mulholland Dr. by Mt. Aso.
Kiev's St. Sofia. Martin Luther King Jr. was there. Act No. 78, Vol. 2.
He grabbed the AK-47, then an ak-47 and his AK; MI5, a PA-28 and CO2. A MiG-29 and a MIG-21.
Tōkyō, Ōsaka, Ryū, café, naïve, Straße.
US troops left the US. It cost ¥1 million, ¥125 yen, £5, £1, €20, US$1 and (US$300–500).
After WWII he was 6'2" and ran 5 km with 10 kg. Fruit, etc. Then e.g. plums at 5 p.m. today.
Juneau, AK 99801.
LET US GO
TXT
echo "[5/6] Text flite misreads is rewritten first"
bash "$TXT2MP3" -d -P names.txt > names.log 2>&1
NORMALIZED=$(sed -n 's/^   Temp files kept at: //p' names.log)/normalized_speech.txt
diff - "$NORMALIZED" <<'TXT'
We flew to Saint Thomas and lived on Elm Street near Doctor Smith on Mulholland Drive by Mount Aso.
Kiev's Saint Sofia. Martin Luther King Junior was there. Act number 78, volume 2.
He grabbed the A K-47, then an A K-47 and his A K; M I-5, a P A-28 and C O-2. A MiG-29 and a Mig-21.
Tokyo, Osaka, Ryu, cafe, naive, Strasse.
U S troops left the U S. It cost 1 million yen, 125 yen, 5 pounds, 1 pound, 20 euros, 1 U S dollar and (300 to 500 U S dollars).
After World War Two he was 6 foot 2 and ran 5 kilometers with 10 kilograms. Fruit, et cetera. Then for example, plums at 5 P M today.
Juneau, AK 99801.
LET US GO
TXT
rm -rf "$(dirname "$NORMALIZED")"

echo "[6/6] -N reads the text as written"
bash "$TXT2MP3" -d -P -N names.txt > raw.log 2>&1
RAW=$(sed -n 's/^   Temp files kept at: //p' raw.log)
test ! -e "$RAW/normalized_speech.txt"
rm -rf "$RAW"
echo PASS
