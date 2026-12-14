#!/usr/bin/env bash
set -euo pipefail

# Always run in the folder where this script is located
cd "$(dirname "$(realpath "$0")")"

INPUT="Print.pdf"
TMP="Print.portrait.tmp.pdf"

if [[ ! -f "$INPUT" ]]; then
    command -v notify-send >/dev/null && notify-send "Rotate PDF" "Could not find $INPUT in this folder."
    exit 1
fi

if command -v qpdf >/dev/null 2>&1; then
    qpdf --rotate=+90:1-z "$INPUT" "$TMP"
elif python3 -c "import pypdf" >/dev/null 2>&1; then
    python3 - "$INPUT" "$TMP" <<'EOF'
import sys
from pypdf import PdfReader, PdfWriter

reader = PdfReader(sys.argv[1])
writer = PdfWriter()
for page in reader.pages:
    if page.mediabox.width > page.mediabox.height:
        page.rotate(90)
    writer.add_page(page)
with open(sys.argv[2], "wb") as f:
    writer.write(f)
EOF
elif python3 -c "import fitz" >/dev/null 2>&1; then
    python3 - "$INPUT" "$TMP" <<'EOF'
import sys, fitz

doc = fitz.open(sys.argv[1])
for page in doc:
    if page.rect.width > page.rect.height:
        page.set_rotation((page.rotation + 90) % 360)
doc.save(sys.argv[2])
EOF
elif command -v pdftk >/dev/null 2>&1; then
    pdftk "$INPUT" cat 1-endeast output "$TMP"
else
    command -v notify-send >/dev/null && notify-send "Rotate PDF" "Install qpdf first: sudo pacman -S qpdf"
    exit 1
fi

mv -f "$TMP" "$INPUT"
command -v notify-send >/dev/null && notify-send "Rotate PDF" "Rotated $INPUT to portrait!"
