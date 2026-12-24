#!/system/bin/sh
# Early boot ZRAM resize before apps start filling swap
LOG=/data/local/tmp/zram_opt.log
TARGET_BYTES=1258291200  # 1200 MB
ALGO="zstd:-1"
STREAMS=4

echo "[$(date)] post-fs-data ZRAM setup" > "$LOG"
[ -d /sys/block/zram0 ] || { echo "[SKIP] no zram0" >> "$LOG"; exit 0; }

if grep -q zram0 /proc/swaps 2>/dev/null; then
  swapoff /dev/block/zram0 2>>"$LOG" || { echo "[WARN] early swapoff failed" >> "$LOG"; exit 0; }
fi

echo 1 > /sys/block/zram0/reset 2>>"$LOG" || true
echo "$STREAMS" > /sys/block/zram0/max_comp_streams 2>/dev/null || true
echo "$ALGO" > /sys/block/zram0/comp_algorithm 2>/dev/null || true
echo "$TARGET_BYTES" > /sys/block/zram0/disksize 2>>"$LOG"
mkswap /dev/block/zram0 >>"$LOG" 2>&1
swapon /dev/block/zram0 >>"$LOG" 2>&1
echo "[OK] Resized zram0 -> $TARGET_BYTES ($ALGO, streams=$STREAMS)" >> "$LOG"
