#!/usr/bin/env bash
set -euo pipefail

# Run Generate.py and capture its output while still printing it live
tmp_log="$(mktemp)"
trap 'rm -f "$tmp_log"' EXIT

python3 Generate.py | tee "$tmp_log"

# Extract the path after "Creating final archive at "
archive_path="$(grep -oE 'Creating final archive at [^[:space:]]+' "$tmp_log" | tail -n 1 | sed 's/^Creating final archive at //')"

if [[ -z "$archive_path" ]]; then
  echo "Error: Could not find 'Creating final archive at <path>' in Generate.py output." >&2
  exit 1
fi

# Convert /mnt/<drive>/... to a relative path if inside the current directory, otherwise use as-is
cwd_win_or_wsl="$(pwd)"
if [[ "$archive_path" == "$cwd_win_or_wsl/"* ]]; then
  relative_path="${archive_path#"$cwd_win_or_wsl/"}"
  echo "Passing archive to MultiServer.py: $relative_path"
  python3 MultiServer.py "$relative_path"
else
  echo "Passing archive to MultiServer.py: $archive_path"
  python3 MultiServer.py "$archive_path"
fi
