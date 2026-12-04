#!/usr/bin/env bash
# Start the miner-polling benchmark stack (project ipc-bench) beside the dev
# stack: site-agent on 127.0.0.1:8012, Influx on 127.0.0.1:8096.
#
#   ./bench-up.sh            # 5000 miners
#   BENCH_MINERS=2000 ./bench-up.sh
#   BENCH_LATENCY_MS=300 BENCH_HANG_SHARE=0.05 ./bench-up.sh
#   BENCH_POLL_CONCURRENCY=256 ./bench-up.sh   # miner requests in flight (sim config: 64)
#
# Then, from setpoint: uv run tools/sims/bench_report.py --minutes 10
# Stop and delete its data with ./bench-down.sh.
set -euo pipefail

STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$STACK_DIR"
ENV_FILE="$STACK_DIR/.env.bench"
SETPOINT_DIR="${SETPOINT_DIR:-$STACK_DIR/../setpoint}"
BENCH_STORAGE="$STACK_DIR/storage/bench"
export SETPOINT_DIR

mkdir -p "$BENCH_STORAGE"
python3 "$SETPOINT_DIR/tools/sims/bench_config.py" \
  --miners "${BENCH_MINERS:-5000}" --zone-size "${BENCH_ZONE_SIZE:-250}" \
  --concurrency "${BENCH_POLL_CONCURRENCY:-0}" \
  --out "$BENCH_STORAGE/site-config.sim.yml"

ZONES="$(python3 -c 'import sys,yaml; print(len(yaml.safe_load(open(sys.argv[1]))["zones"]))' "$BENCH_STORAGE/site-config.sim.yml")"
BENCH_VFD_UNITS="$(seq -s, 1 "$ZONES")"
export BENCH_VFD_UNITS

COMPOSE=(docker compose -p ipc-bench -f compose.yml -f compose.dev.yml -f compose.bench.yml --env-file "$ENV_FILE")
"${COMPOSE[@]}" up -d influxdb
"${COMPOSE[@]}" up -d site-agent
"${COMPOSE[@]}" --profile sim up -d
echo "[ipc-bench] site-agent http://127.0.0.1:8012  influx http://127.0.0.1:8096  zones=$ZONES"
