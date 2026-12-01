#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${STORAGE_REMOTE:?Authorized Supabase S3 remote required}"
: "${RCLONE_REMOTE:?Authorized Google Drive remote required}"
: "${AGE_RECIPIENT:?Encryption recipient required}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
stamp=$(date -u +%Y%m%dT%H%M%SZ)
name="Sardunya-Media-$stamp.tar.gz.age"
mkdir "$work/media"
rclone copy "$STORAGE_REMOTE" "$work/media"
rclone check "$STORAGE_REMOTE" "$work/media" --download
(cd "$work/media" && find . -type f -print0 | sort -z | xargs -0 -r sha256sum) > "$work/SHA256SUMS"
test -s "$work/SHA256SUMS"
tar -C "$work" -czf - media SHA256SUMS | age -r "$AGE_RECIPIENT" -o "$work/$name"
test -s "$work/$name"
rclone copyto "$work/$name" "${RCLONE_REMOTE%/}/$name" --immutable
rclone check "$work" "${RCLONE_REMOTE%/}" --include "/$name" --one-way --download
echo "Encrypted media archive transferred; restore test still required."
