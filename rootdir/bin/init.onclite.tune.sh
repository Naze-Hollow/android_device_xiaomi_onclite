#!/vendor/bin/sh
#
# onclite (Redmi 7 / Y3) RAM tier tuning.
#
# The same ROM image runs on the 2 GB, 3 GB and 4 GB variants, so pick the
# ZRAM size and memory tuning from MemTotal instead of hardcoding one setup.
# Started by vendor.onclite-tune (init.qcom.rc) at late-fs, which runs as
# qti_init_shell with access to zram/swap/cpu_boost sysfs.

MemTotal=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo 2>/dev/null)
[ -n "$MemTotal" ] || MemTotal=2097152

# 2 GB variants report ~1.8-1.9 GB, 3 GB ~2.7-2.8 GB, 4 GB ~3.7-3.8 GB.
if [ "$MemTotal" -le 2300000 ]; then
    TIER="2gb"
    ZRAM_MB=1536
    SWAPPINESS=100
    DIRTY_RATIO=15
    DIRTY_BG_RATIO=5
elif [ "$MemTotal" -le 3400000 ]; then
    TIER="3gb"
    ZRAM_MB=2048
    SWAPPINESS=80
    DIRTY_RATIO=15
    DIRTY_BG_RATIO=7
else
    TIER="4gb"
    ZRAM_MB=3072
    SWAPPINESS=60
    DIRTY_RATIO=20
    DIRTY_BG_RATIO=10
fi

# VM / reclaim tuning: keep reclaim responsive instead of stalling the UI on
# dirty page writeback, and use zram-friendly readahead.
echo "$SWAPPINESS" > /proc/sys/vm/swappiness
echo 0 > /proc/sys/vm/page-cluster
echo "$DIRTY_RATIO" > /proc/sys/vm/dirty_ratio
echo "$DIRTY_BG_RATIO" > /proc/sys/vm/dirty_background_ratio
echo 200 > /proc/sys/vm/dirty_expire_centisecs
echo 500 > /proc/sys/vm/dirty_writeback_centisecs

# CPU input boost for snappy touch and UI on both clusters (kernel cpu-boost).
echo "0:1401600 4:1401600" > /sys/module/cpu_boost/parameters/input_boost_freq
echo 64 > /sys/module/cpu_boost/parameters/input_boost_ms

# ZRAM: lz4 is much cheaper on the Cortex-A53/Kryo cores than zstd, keeping
# frame times stable while swapping. The size is chosen from RAM above.
if [ -e /sys/block/zram0/disksize ] && ! grep -q '/dev/block/zram0' /proc/swaps 2>/dev/null; then
    echo lz4 > /sys/block/zram0/comp_algorithm
    echo $((ZRAM_MB * 1024 * 1024)) > /sys/block/zram0/disksize
    [ -e /sys/kernel/slab/zs_handle ] && echo 0 > /sys/kernel/slab/zs_handle/store_user
    [ -e /sys/kernel/slab/zspage ] && echo 0 > /sys/kernel/slab/zspage/store_user
    mkswap /dev/block/zram0 >/dev/null 2>&1
    swapon /dev/block/zram0 -p 32758 2>/dev/null
fi

echo "onclite-tune: MemTotal=${MemTotal}kB tier=$TIER zram=${ZRAM_MB}MB swappiness=$SWAPPINESS" > /dev/kmsg
