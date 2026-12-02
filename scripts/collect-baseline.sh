#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

OUT_DIR="\${OUT_DIR:-$HOME/vps-eval-lab}"
mkdir -p "$OUT_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="$OUT_DIR/baseline-$STAMP.txt"

{
  echo "VPS evaluation lab - guest baseline"
  echo "Collected (UTC): $(date -u --iso-8601=seconds)"
  echo
  echo "== Kernel =="
  uname -a
  echo
  echo "== Operating system =="
  if [[ -r /etc/os-release ]]; then cat /etc/os-release; else echo "/etc/os-release unavailable"; fi
  echo
  echo "== CPU =="
  if command -v lscpu >/dev/null 2>&1; then lscpu; else echo "lscpu not installed"; fi
  echo
  echo "== Memory =="
  if command -v free >/dev/null 2>&1; then free -h; else echo "free not installed"; fi
  echo
  echo "== Block devices =="
  if command -v lsblk >/dev/null 2>&1; then lsblk -o NAME,SIZE,TYPE,ROTA,FSTYPE,MOUNTPOINT; else echo "lsblk not installed"; fi
  echo
  echo "== Filesystems =="
  if command -v df >/dev/null 2>&1; then df -hT; else echo "df not installed"; fi
  echo
  echo "== Network interfaces =="
  if command -v ip >/dev/null 2>&1; then ip -br addr; else echo "ip command not installed"; fi
  echo
  echo "== Routes =="
  if command -v ip >/dev/null 2>&1; then ip route; else echo "ip command not installed"; fi
  echo
  echo "== Tool versions =="
  for tool in sysbench fio iperf3 mpstat vmstat ping mtr; do
    if command -v "$tool" >/dev/null 2>&1; then
      printf '%s: ' "$tool"
      case "$tool" in
        mpstat) mpstat -V 2>&1 | head -n 1 || true ;;
        vmstat) vmstat -V 2>&1 | head -n 1 || true ;;
        ping) ping -V 2>&1 | head -n 1 || true ;;
        mtr) mtr --version 2>&1 | head -n 1 || true ;;
        *) "$tool" --version 2>&1 | head -n 1 || true ;;
      esac
    else
      echo "$tool: not installed"
    fi
  done
  echo
  echo "Note: redact private addresses and infrastructure identifiers before sharing."
} | tee "$OUT_FILE"

printf '\\nSaved baseline to: %s\\n' "$OUT_FILE"
