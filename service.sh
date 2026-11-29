#!/system/bin/sh
# ===========================================================
#  Memory Recycle  v1.0
#  轻量级内存回收：应用后台超时后冻结 / 回收
#
#  说明：
#    本版本只实现核心逻辑 —— 后台超时回收。
#    不含子进程清理、缓存清理、暂停检测、游戏模式等附加能力。
# ===========================================================

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
[ -f "$MODDIR/module.prop" ] || MODDIR=/data/adb/modules/mem_recycle
MODDIR=$(cd "$MODDIR" 2>/dev/null && pwd) || MODDIR=/data/adb/modules/mem_recycle

LOG=/data/local/tmp/mem_recycle.log
ST=/data/local/tmp/mem_recycle_state
PSF=/data/local/tmp/mem_recycle_ps

log() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> "$LOG"; }

mkdir -p "$ST" 2>/dev/null

# ---------- 读取配置 ----------
[ -f "$MODDIR/config.conf" ] && . "$MODDIR/config.conf"
LIST=${LIST:-"com.tencent.mm:900:1"}
WHITE=${WHITE:-"com.android.systemui"}
INTERVAL=${INTERVAL:-10}

# ---------- 单实例保护 ----------
MY_PID=$$
OTHER=""
for P in $(timeout 5 ps -A -o PID 2>/dev/null | tail -n +2); do
  [ "$P" = "$MY_PID" ] && continue
  L=$(readlink "/proc/$P/cwd" 2>/dev/null)
  [ "$L" = "$MODDIR" ] && { OTHER="$P"; break; }
done
if [ -n "$OTHER" ]; then
  log "已有实例 PID=$OTHER，本实例退出"
  exit 0
fi

# ---------- 日志轮转 ----------
if [ -f "$LOG" ]; then
  SZ=$(wc -c < "$LOG" 2>/dev/null)
  if [ "${SZ:-0}" -gt 262144 ] 2>/dev/null; then
    tail -c 131072 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG"
  fi
fi

log "v1.0 启动，回收列表: $LIST"

# ---------- 工具函数 ----------
pid_of() {
  awk -v n="$1" '$2 == n {print $1; exit}' "$PSF" 2>/dev/null
}

rss_of() {
  awk '/VmRSS/{print $2; exit}' "/proc/$1/status" 2>/dev/null
}

fg_pkg() {
  timeout 3 dumpsys activity activities 2>/dev/null \
    | grep -m1 'topResumedActivity\|mResumedActivity' \
    | sed -n 's/.* \([a-zA-Z0-9_.]*\)\/.*/\1/p' | head -1
}

is_playing() {
  timeout 3 dumpsys media_session 2>/dev/null \
    | grep -qi "state=3" && return 0
  return 1
}

# ---------- 主循环 ----------
while true; do
  NOW=$(date +%s)
  timeout 5 ps -A -o PID,NAME > "$PSF" 2>/dev/null
  FG=$(fg_pkg)
  PLAY=0
  is_playing && PLAY=1

  for ITEM in $LIST; do
    PKG=${ITEM%%:*}
    REST=${ITEM#*:}
    TMO=${REST%%:*}
    GUARD=${REST##*:}

    # 白名单跳过
    SKIP=0
    for W in $WHITE; do [ "$PKG" = "$W" ] && SKIP=1; done
    [ "$SKIP" = "1" ] && continue

    # 在前台：重置计时
    if [ "$PKG" = "$FG" ]; then
      echo "$NOW" > "$ST/$PKG"
      continue
    fi

    # 进程不存在：清状态
    PID=$(pid_of "$PKG")
    if [ -z "$PID" ]; then
      rm -f "$ST/$PKG"
      continue
    fi

    # 播放保护
    if [ "$GUARD" = "1" ] && [ "$PLAY" = "1" ]; then
      echo "$NOW" > "$ST/$PKG"
      continue
    fi

    # 首次记录
    LAST=$(cat "$ST/$PKG" 2>/dev/null)
    if [ -z "$LAST" ]; then
      echo "$NOW" > "$ST/$PKG"
      continue
    fi

    # 超时回收
    DIFF=$((NOW - LAST))
    if [ "$DIFF" -ge "$TMO" ]; then
      R=$(rss_of "$PID")
      for P in $(awk -v n="$PKG" '$2 == n {print $1}' "$PSF" 2>/dev/null); do
        kill -9 "$P" 2>/dev/null
      done
      log "回收 $PKG（后台 ${DIFF}s，RSS=${R:-0}KB）"
      rm -f "$ST/$PKG"
    fi
  done

  sleep "$INTERVAL"
done
