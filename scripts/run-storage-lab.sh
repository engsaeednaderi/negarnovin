#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

command -v fio >/dev/null 2>&1 || { echo "fio is required; install it using your distribution policy." >&2; exit 1; }

HOME_REAL="$(cd "$HOME" && pwd -P)"
AVAIL_KIB="$(df -Pk "$HOME_REAL" | awk 'NR==2 {print $4}')"
[[ "$AVAIL_KIB" =~ ^[0-9]+$ ]] || { echo "Unable to determine available space in the home filesystem." >&2; exit 1; }
(( AVAIL_KIB >= 1572864 )) || { echo "At least 1.5 GiB free space is required in the home filesystem." >&2; exit 1; }

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_DIR="$HOME_REAL/vps-eval-lab-storage-$STAMP"
mkdir -m 700 "$OUT_DIR"
TEST_FILE="$OUT_DIR/fio-test.bin"
cleanup() { rm -f -- "$TEST_FILE"; }
trap cleanup EXIT INT TERM

{
  echo "VPS evaluation lab - file-based storage exercise"
  echo "Collected (UTC): $(date -u --iso-8601=seconds)"
  echo "Test file: $TEST_FILE"
  echo "Test file size: 1 GiB"
  echo "Note: only the temporary file created by this script is targeted."
  echo
  echo "== Prepare temporary test file (write workload) =="
  fio --name=prepare --filename="$TEST_FILE" --size=1G \\
    --rw=write --bs=1M --direct=1 --iodepth=8 \\
    --group_reporting --end_fsync=1
  echo
  echo "== Sequential read =="
  fio --name=seqread --filename="$TEST_FILE" --size=1G \\
    --rw=read --bs=1M --direct=1 --iodepth=8 \\
    --time_based --runtime=30 --ramp_time=3 \\
    --group_reporting
  echo
  echo "== 4 KiB random read =="
  fio --name=randread --filename="$TEST_FILE" --size=1G \\
    --rw=randread --bs=4k --direct=1 --iodepth=16 \\
    --time_based --runtime=30 --ramp_time=3 \\
    --group_reporting
  echo
  echo "The temporary test file will be removed; this directory retains the console log."
} 2>&1 | tee "$OUT_DIR/fio-results.txt"

printf '\\nSaved fio results to: %s\\n' "$OUT_DIR/fio-results.txt"
