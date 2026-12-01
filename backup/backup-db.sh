#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${DATABASE_URL:?Missing database connection}"
: "${AGE_RECIPIENT:?Missing encryption recipient}"
: "${RCLONE_REMOTE:?Missing authorized backup remote}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
stamp=$(date -u +%Y%m%dT%H%M%SZ)
name="Sardunya-DB-$stamp.dump.age"
pg_dump --format=custom --no-owner --no-acl --schema=public --schema=auth --schema=storage --file="$work/db.dump" "$DATABASE_URL"
pg_restore --list "$work/db.dump" > "$work/inventory"
test -s "$work/inventory"
age -r "$AGE_RECIPIENT" -o "$work/$name" "$work/db.dump"
test -s "$work/$name"
rclone copyto "$work/$name" "${RCLONE_REMOTE%/}/$name" --immutable
rclone check "$work" "${RCLONE_REMOTE%/}" --include "/$name" --one-way --download
echo "Encrypted database archive uploaded and checked; restore and media backup not yet verified."
