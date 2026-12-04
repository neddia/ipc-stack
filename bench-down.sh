#!/usr/bin/env bash
# Stop the miner-polling benchmark stack and delete its Influx volume and
# storage, so the next run starts clean. The dev stack is not touched.
set -euo pipefail

STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$STACK_DIR"
export SETPOINT_DIR="${SETPOINT_DIR:-$STACK_DIR/../setpoint}"
docker compose -p ipc-bench -f compose.yml -f compose.dev.yml -f compose.bench.yml \
  --env-file "$STACK_DIR/.env.bench" --profile sim --profile ui down -v
rm -rf "$STACK_DIR/storage/bench"
echo "[ipc-bench] stopped; bench Influx volume and storage removed"
