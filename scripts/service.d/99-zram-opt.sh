#!/system/bin/sh
# Wait for Frosty boot.log completion before overriding page-cluster
LOG=/data/local/tmp/zram_opt.log
FROSTY_LOG=/data/adb/modules/Frosty/logs/boot.log
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
i=0
while [ "$i" -lt 90 ]; do
  grep -q "Boot complete" "$FROSTY_LOG" 2>/dev/null && break
  sleep 2
  i=$((i + 1))
done
echo 0 > /proc/sys/vm/page-cluster 2>/dev/null || true
echo 100 > /proc/sys/vm/swappiness 2>/dev/null || true
echo "[$(date)] [OK] page-cluster=$(cat /proc/sys/vm/page-cluster) swappiness=$(cat /proc/sys/vm/swappiness) disksize=$(cat /sys/block/zram0/disksize)" >> "$LOG"
