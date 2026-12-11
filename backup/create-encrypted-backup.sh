#!/usr/bin/env bash
# Run only on an authorized isolated worker with a compatible pg_dump.
# Output is encrypted locally; no upload or production writes.
set -euo pipefail
umask 077
: "${DATABASE_URL:?Missing database connection}"
: "${AWS_ACCESS_KEY_ID:?Missing storage access key}"
: "${AWS_SECRET_ACCESS_KEY:?Missing storage secret}"
: "${AGE_RECIPIENT:?Missing offline recovery public key}"
: "${BACKUP_OUTPUT_DIR:?Missing private output directory}"
for cmd in pg_dump pg_restore aws age python3 tar git; do command -v "$cmd" >/dev/null; done
export PGSSLMODE=require PGCONNECT_TIMEOUT=15 AWS_DEFAULT_REGION=eu-central-1 AWS_PAGER=""
endpoint=https://qhhvhuomfqhkrvcwxwgp.storage.supabase.co/storage/v1/s3
work=$(mktemp -d)
partial=''
trap 'rm -rf -- "$work"; if [[ -n "$partial" ]]; then rm -f -- "$partial"; fi' EXIT
mkdir -p "$work/storage" "$BACKUP_OUTPUT_DIR"
# Suppress raw diagnostics that could expose private identifiers in public CI.
pg_dump --format=custom --no-owner --dbname="$DATABASE_URL" --file="$work/database.dump" >"$work/db.log" 2>&1 || { echo "Database dump failed"; exit 1; }
pg_restore --list "$work/database.dump" >/dev/null 2>&1
rm "$work/db.log"
aws --endpoint-url "$endpoint" s3api list-buckets --output json >"$work/buckets.json" 2>"$work/storage.log" || { echo "Storage listing failed"; exit 1; }
python3 - "$work" "$endpoint" <<'PY'
import json, pathlib, re, subprocess, sys
root=pathlib.Path(sys.argv[1])
for bucket in json.loads((root/'buckets.json').read_text())['Buckets']:
    name=bucket['Name']
    if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]*',name):
        raise SystemExit('Unsupported bucket name')
    target=root/'storage'/name
    target.mkdir()
    with (root/'storage.log').open('ab') as log:
        result=subprocess.run(['aws','--endpoint-url',sys.argv[2],'s3','sync','s3://'+name,str(target),'--only-show-errors'],stdout=log,stderr=log)
    if result.returncode:
        raise SystemExit('Storage download failed')
PY
rm "$work/storage.log"
git archive --format=tar refs/remotes/origin/main >"$work/source.tar"
git rev-parse refs/remotes/origin/main >"$work/source-commit.txt"
git archive --format=tar HEAD >"$work/backup-tools-source.tar"
python3 - "$work" <<'PY'
import hashlib,json,pathlib,sys
root=pathlib.Path(sys.argv[1])
items=[]
for p in sorted(root.rglob('*')):
    if p.is_file():
        with p.open('rb') as f:
            digest=hashlib.file_digest(f,'sha256').hexdigest()
        items.append({'path':p.relative_to(root).as_posix(),'bytes':p.stat().st_size,'sha256':digest})
(root/'manifest.json').write_text(json.dumps({'format':1,'consistent_cross_service_snapshot':False,'restore_tested':False,'files':items},indent=2))
PY
out="$BACKUP_OUTPUT_DIR/sardunya-$(date -u +%Y%m%dT%H%M%SZ).tar.gz.age"
partial=$(mktemp "$BACKUP_OUTPUT_DIR/.backup-XXXXXX")
tar -C "$work" -czf - . | age -r "$AGE_RECIPIENT" -o "$partial"
test -s "$partial"
mv -n -- "$partial" "$out"
test ! -e "$partial"
partial=''
echo "Encrypted candidate created; independent storage and restore verification still required."
