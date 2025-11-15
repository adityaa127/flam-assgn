#!/usr/bin/env bash
set -euo pipefail
echo "Simple verification script for queuectl"
if ! command -v queuectl &>/dev/null; then
  echo "queuectl not installed. Run: pip install -e ."
  exit 1
fi
TMPDB=$(mktemp)
export QUEUECTL_DB="$TMPDB"
echo "Using temp DB: $TMPDB"
queuectl enqueue '{"id":"t1","command":"echo ok","max_retries":1}'
queuectl worker start --count 1 &
W=$!
sleep 3
queuectl worker stop || true
queuectl status
echo "verify complete"
