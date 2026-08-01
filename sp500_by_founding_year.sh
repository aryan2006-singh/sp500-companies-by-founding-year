#!/usr/bin/env bash
# Download the S&P 500 constituents CSV and print company name, headquarters
# location, and founding year, sorted by founding year.
#
# Usage:
#   ./sp500_by_founding_year.sh [csv_url] [table|csv] [asc|desc]
#
# Defaults:
#   csv_url  https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv
#   format   table
#   order    asc

set -euo pipefail

CSV_URL="${1:-https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv}"
FORMAT="${2:-table}"
ORDER="${3:-asc}"

PY=python3
command -v "$PY" >/dev/null 2>&1 || PY=python
command -v "$PY" >/dev/null 2>&1 || { echo "error: python3 (or python) is required" >&2; exit 1; }

TMP_CSV="$(mktemp)"
trap 'rm -f "$TMP_CSV"' EXIT

curl -fsSL "$CSV_URL" -o "$TMP_CSV"

"$PY" - "$TMP_CSV" "$FORMAT" "$ORDER" <<'PYEOF'
import csv
import re
import sys

path, fmt, order = sys.argv[1], sys.argv[2], sys.argv[3]

# The "Founded" column isn't always a clean 4-digit year (e.g. "2013 (1888)",
# "1975/1977 (1997)"), so we take the first 4-digit number as the sort key
# while keeping the original text for display.
rows = []
with open(path, newline="", encoding="utf-8") as f:
    for row in csv.DictReader(f):
        founded_raw = row.get("Founded", "").strip()
        match = re.search(r"\d{4}", founded_raw)
        year = int(match.group()) if match else None
        rows.append((row.get("Security", "").strip(), row.get("Headquarters Location", "").strip(), year, founded_raw))

rows.sort(key=lambda r: (r[2] is None, r[2]), reverse=(order == "desc"))

if fmt == "csv":
    writer = csv.writer(sys.stdout)
    writer.writerow(["Company", "Location", "Founding Year"])
    for name, location, year, raw in rows:
        writer.writerow([name, location, year if year is not None else raw])
else:
    name_w = max(len(r[0]) for r in rows)
    loc_w = max(len(r[1]) for r in rows)
    print(f"{'Company':<{name_w}}  {'Location':<{loc_w}}  Founding Year")
    print(f"{'-' * name_w}  {'-' * loc_w}  -------------")
    for name, location, year, raw in rows:
        print(f"{name:<{name_w}}  {location:<{loc_w}}  {year if year is not None else raw}")
PYEOF
