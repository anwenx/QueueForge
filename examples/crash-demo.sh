#!/usr/bin/env bash
# Kill a worker mid-job and watch a second worker recover it.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
export QF_DB_PATH="$tmp/demo.db" QF_LEASE_MS=2000 QF_REAPER_MS=500 QF_LOG_LEVEL=silent
pid=""
trap '[ -n "$pid" ] && kill -9 "$pid" 2>/dev/null; rm -rf "$tmp"' EXIT

qf() { node bin/queueforge.js "$@" 2>/dev/null; }
field() { node -pe "JSON.parse(require('fs').readFileSync(0,'utf8')).$1"; }
show() { echo "   state=$(qf get "$id" | field state) attempts=$(qf get "$id" | field attempts)"; }
start_worker() { node bin/queueforge.js worker --handlers examples/crash-handler.js 2>/dev/null & pid=$!; }

id=$(qf enqueue --type slow | field job.id)
echo "1. Job queued"

start_worker
sleep 1.5
echo "2. Worker A is running it"; show

{ kill -9 "$pid"; wait "$pid"; } 2>/dev/null || true
echo "3. Worker A killed with kill -9"; show

start_worker
echo "4. Worker B started; waiting for the lease to expire"
for _ in $(seq 60); do
  [ "$(qf get "$id" | field state)" = succeeded ] && break
  sleep 0.5
done
echo "5. Result"; show
[ "$(qf get "$id" | field state)" = succeeded ]
