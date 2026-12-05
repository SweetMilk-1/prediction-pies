#!/usr/bin/env bash
set -euo pipefail
umask 077

: "${GPG_RECIPIENT:?Set GPG_RECIPIENT to a GPG encryption key}"
output=${1:?Usage: db-backup.sh OUTPUT.sql.zst.gpg}

mkdir -p -- "$(dirname -- "$output")"
if [[ -e $output ]]; then
  printf 'File already exists: %s\n' "$output" >&2
  exit 1
fi

tmpdir=$(mktemp -d -- "${output}.tmp.XXXXXXXX")
trap 'rm -rf -- "$tmpdir"' EXIT

# PostgreSQL connection is provided through PGHOST, PGPORT,
# PGUSER, PGDATABASE and (where required) PGPASSWORD.
pg_dump --format=plain --no-owner --no-privileges |
  zstd -T0 -3 |
  gpg --batch --compress-algo none --encrypt \
    --recipient "$GPG_RECIPIENT" \
    --output "$tmpdir/backup"

mv -- "$tmpdir/backup" "$output"
printf 'Saved encrypted backup: %s\n' "$output"
