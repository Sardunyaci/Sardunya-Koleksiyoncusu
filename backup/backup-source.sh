#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${AGE_RECIPIENT:?Missing encryption recipient}"
: "${RCLONE_REMOTE:?Missing authorized remote}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
root=$(git rev-parse --show-toplevel)
commit=$(git -C "$root" rev-parse refs/remotes/origin/main)
stamp=$(date -u +%Y%m%dT%H%M%SZ)
name="Sardunya-Source-$stamp-${commit:0:12}.tar.gz.age"
git -C "$root" archive --format=tar.gz "$commit" | age -r "$AGE_RECIPIENT" -o "$work/$name"
test -s "$work/$name"
rclone copyto "$work/$name" "${RCLONE_REMOTE%/}/$name" --immutable
rclone check "$work" "${RCLONE_REMOTE%/}" --include "/$name" --one-way --download
echo "Encrypted tracked source snapshot transferred; commit $commit"
