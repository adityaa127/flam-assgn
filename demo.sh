#!/usr/bin/env bash
set -euo pipefail
echo "Demo: enqueue a successful job and a failing job, start worker and show DLQ"
# ensure CLI is installed in editable mode or in PYTHONPATH
if ! command -v queuectl &>/dev/null; then
  echo "queuectl command not found. Try: pip install -e ."
  exit 1
fi
echo "Enqueue job success"
queuectl enqueue '{"id":"demo-success","command":"echo success","max_retries":2}'
echo "Enqueue job fail"
queuectl enqueue '{"id":"demo-fail","command":"bash -c "exit 2"","max_retries":2}'
echo "Start one worker in background"
queuectl worker start --count 1 &
WORKER_PID=$!
echo "Waiting 6 seconds for processing..."
sleep 6
echo "Stopping worker"
queuectl worker stop || true
echo "Status:"
queuectl status
echo "DLQ list:"
queuectl dlq list
echo "Demo finished."
