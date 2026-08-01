# S&P 500 Companies by Founding Year

Downloads the [S&P 500 constituents CSV](https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv)
and prints company name, headquarters location, and founding year — sorted by founding year.

## Usage

```bash
./sp500_by_founding_year.sh [csv_url] [table|csv] [asc|desc]
```

All arguments are optional:

| Arg | Description | Default |
|---|---|---|
| `csv_url` | Source CSV URL | the datasets.coop S&P 500 CSV above |
| format | `table` (aligned columns) or `csv` | `table` |
| order | `asc` (oldest first) or `desc` (newest first) | `asc` |

### Examples

```bash
# Default: table, oldest founded first
./sp500_by_founding_year.sh

# CSV output, newest first
./sp500_by_founding_year.sh "" csv desc

# Redirect CSV output to a file
./sp500_by_founding_year.sh "" csv > sp500_by_year.csv
```

## Notes

- Requires `curl` and `python3` (falls back to `python`).
- The CSV's `Headquarters Location` field contains embedded commas (e.g. `"New York City, New York"`),
  so parsing uses Python's `csv` module rather than a naive comma-split.
- The `Founded` column isn't always a clean year — some rows include notes like `2013 (1888)` or
  `1975/1977 (1997)`. The script sorts on the first 4-digit number found and displays the original
  value when no year is found.
