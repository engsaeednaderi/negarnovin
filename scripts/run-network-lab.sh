#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

SERVER="\${SERVER:-}"
DURATION="\${DURATION:-30}"
if [[ -z "$SERVER" ]]; then
  echo "Set SERVER to the authorised iperf3 server address." >&2
  exit 1
fi
if [[ "\${I_HAVE_PERMISSION:-}" != "yes" ]]; then
  echo "Refusing to run: set I_HAVE_PERMISSION=yes only after the endpoint operator has authorised the tests." >&2
  exit 1
fi
[[ "$DURATION" =~ ^[0-9]+$ ]] && (( DURATION >= 5 && DURATION <= 30 )) || { echo "DURATION must be an integer from 5 to 30 seconds." >&2; exit 1; }

for tool in iperf3 ping mtr; do
  command -v "$tool" >/dev/null 2>&1 || { echo "$tool is required; install it using your distribution policy." >&2; exit 1; }
done

OUT_DIR="\${OUT_DIR:-$HOME/vps-eval-lab}"
mkdir -p "$OUT_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
RUN_DIR="$OUT_DIR/network-$STAMP"
mkdir -m 700 "$RUN_DIR"

{
  echo "VPS evaluation lab - authorised network exercise"
  echo "Collected (UTC): $(date -u --iso-8601=seconds)"
  echo "Endpoint: $SERVER"
  echo "Permission confirmation: I_HAVE_PERMISSION=yes"
  echo "TCP stream count: 1"
  echo "TCP test duration: $DURATION seconds"
  echo
  echo "== Client to server =="
  iperf3 -c "$SERVER" -t "$DURATION" -O 3 --json | tee "$RUN_DIR/iperf-forward.json"
  echo
  echo "== Reverse direction =="
  iperf3 -c "$SERVER" -R -t "$DURATION" -O 3 --json | tee "$RUN_DIR/iperf-reverse.json"
  echo
  echo "== Ping: 100 probes =="
  ping -n -c 100 "$SERVER" | tee "$RUN_DIR/ping.txt"
  echo
  echo "== MTR: 100 cycles =="
  mtr -r -w -z -c 100 "$SERVER" | tee "$RUN_DIR/mtr.txt"
  echo
  echo "Do not interpret intermediate-hop ICMP loss as end-to-end packet loss without checking the destination."
} 2>&1 | tee "$RUN_DIR/network-summary.txt"

printf '\\nSaved network results to: %s\\n' "$RUN_DIR"
