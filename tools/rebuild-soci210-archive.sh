#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
archive=${1:-"$repo_root/static/exploring-statistics-r/downloads/SOCI210_Labs_Fall2026.zip"}
archive=$(cd "$(dirname "$archive")" && pwd)/$(basename "$archive")

readonly files=(
  SOCI210/README.md
  SOCI210/SOCI210.Rproj
  SOCI210/_setup.R
  SOCI210/famelo-codebook.html
  SOCI210/famelo_codebook.csv
  SOCI210/labs/lab01.R
  SOCI210/labs/lab02.R
  SOCI210/labs/lab03.R
  SOCI210/labs/lab04.R
  SOCI210/labs/lab05.R
  SOCI210/labs/lab06.R
  SOCI210/data/famelo_soci210_students.rds
  SOCI210/data/codebooks/Famelo.Nepal.Child2Codebook.xlsx
  SOCI210/data/codebooks/Famelo2.Nepal.Child1Codebook.xlsx
  SOCI210/data/codebooks/Famelo2_Nepal_AdultCodebook.xlsx
)

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

archive_entries=$(unzip -Z1 "$archive")
for file in "${files[@]}"; do
  if ! grep -Fqx "$file" <<<"$archive_entries"; then
    echo "Required teaching material is missing: $file" >&2
    exit 1
  fi
done

unzip -qq "$archive" "${files[@]}" -d "$tmp_dir"

clean_archive="$tmp_dir/SOCI210_Labs_Fall2026.clean.zip"
(
  cd "$tmp_dir"
  COPYFILE_DISABLE=1 zip -X -q "$clean_archive" "${files[@]}"
)

mv "$clean_archive" "$archive"
echo "Rebuilt $archive with ${#files[@]} allowlisted files."
