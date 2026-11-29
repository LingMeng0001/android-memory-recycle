#!/system/bin/sh
# 卸载时清理运行时数据
rm -rf /data/local/tmp/mem_recycle_state 2>/dev/null
rm -f /data/local/tmp/mem_recycle_ps 2>/dev/null
rm -f /data/local/tmp/mem_recycle.log 2>/dev/null
exit 0