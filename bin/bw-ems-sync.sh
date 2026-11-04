#!/usr/bin/env bash
# Export a single Bitwarden folder (plus its subfolders) to a CSV for 1Password.
# The full vault export never touches disk: it is streamed from `bw` straight
# into Python, which keeps only the wanted folder and writes the result to a
# RAM-backed, user-private directory.

set -euo pipefail
umask 077   # anything created is readable by you only

FID="b436085a-14e3-47b7-ba9c-b26e01418013"

# $XDG_RUNTIME_DIR (usually /run/user/1000) is tmpfs (RAM) and private to you.
OUT="${XDG_RUNTIME_DIR:-/dev/shm}/bw-ems.csv"

# Unlock only if there isn't already a session in this shell
if [ -z "${BW_SESSION:-}" ]; then
  BW_SESSION=$(bw unlock --raw)
  export BW_SESSION
fi

bw sync >/dev/null

# The CSV export lists folders by name, not ID, so look the name up
FOLDER=$(bw get folder "$FID" | jq -r .name)
echo "Exporting folder: $FOLDER" >&2

# --raw sends the export to stdout instead of a file
bw export --format csv --raw | FOLDER="$FOLDER" OUT="$OUT" python3 -c '
import csv, io, os, sys

folder = os.environ["FOLDER"]
out = os.environ["OUT"]

src = io.TextIOWrapper(sys.stdin.buffer, encoding="utf-8-sig", newline="")
reader = csv.DictReader(src)

count = 0
with open(out, "w", encoding="utf-8", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=reader.fieldnames)
    writer.writeheader()
    for row in reader:
        name = row.get("folder") or ""
        if name == folder or name.startswith(folder + "/"):
            writer.writerow(row)
            count += 1

print(f"Wrote {count} items to {out}", file=sys.stderr)
'

bw lock >/dev/null
unset BW_SESSION

echo "Import that file into 1Password, then delete it with: rm \"$OUT\"" >&2
echo "(It is in RAM, so it also disappears on reboot.)" >&2

