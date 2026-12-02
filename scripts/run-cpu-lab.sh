#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

command -v sysbench >/dev/null 2>&1 || { echo "sysbench is required; install it using your distribution policy." >&2; exit 1; }

DURATION="\${DURATION:-60}"
THREADS="\${THREADS:-4}"
[[ "$DURATION" =~ ^[0-9]+$ ]] && (( DURATION >= 10 && DURATION <= 120 )) || { echo "DURATION must be an integer from 10 to 120 seconds." >&2; exit 1; }
[[ "$THREADS" =~ ^[0-9]+$ ]] && (( THREADS >= 1 && THREADS <= 64 )) || { echo "THREADS must be an integer from 1 to 64." >&2; exit 1; }

OUT_DIR="\${OUT_DIR:-$HOME/vps-eval-lab}"
mkdir -p "$OUT_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="$OUT_DIR/cpu-$STAMP.txt"

{
  echo "VPS evaluation lab - CPU exercise"
  echo "Collected (UTC): $(date -u --iso-8601=seconds)"
  echo "Duration per run: $DURATION seconds"
  echo "Multi-thread count: $THREADS"
  echo
  echo "== CPU observations (before) =="
  if command -v mpstat >/dev/null 2>&1; then mpstat -P ALL 1 5; else echo "mpstat not installed"; fi
  echo
  echo "== sysbench single-thread =="
  sysbench cpu --threads=1 --time="$DURATION" --cpu-max-prime=20000 run
  echo
  echo "== sysbench multi-thread =="
  sysbench cpu --threads="$THREADS" --time="$DURATION" --cpu-max-prime=20000 run
  echo
  echo "== CPU observations (after) =="
  if command -v mpstat >/dev/null 2>&1; then mpstat -P ALL 1 5; else echo "mpstat not installed"; fi
  echo
  echo "Note: repeat the complete exercise at least three times and report median and range."
} 2>&1 | tee "$OUT_FILE"

printf '\\nSaved CPU results to: %s\\n' "$OUT_FILE"
