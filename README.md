# Memory Recycle

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-Android%208.0%2B-green.svg)
![Root](https://img.shields.io/badge/Root-KernelSU%20%7C%20Magisk-orange.svg)
![Release](https://img.shields.io/badge/Release-v6.2-brightgreen.svg)

轻量级 Android 内存回收模块，基于 **KernelSU / Magisk** 运行。

对指定应用在进入后台并空闲超过设定时间后执行回收，降低后台内存占用与电量消耗。

---

## 功能

- **后台超时回收** — 应用进入后台超过设定时间后自动回收
- **前台自动重置** — 应用回到前台时计时归零
- **播放保护** — 检测到音频播放时不回收（可关闭）
- **白名单** — 指定应用永不回收
- **单实例保护** — 避免重复启动导致多份进程
- **日志轮转** — 日志超过 256KB 自动截断，不会撑爆存储

---

## 安装

1. 下载 [Releases](../../releases) 中的 `mem_recycle_*.zip`
2. 在 KernelSU / Magisk 管理器中**从本地安装**
3. 重启设备

安装后模块会随系统启动自动运行。

---

## 配置

编辑模块目录下的 `config.conf`：

```sh
# 格式：包名:超时秒数:是否保护
LIST="com.tencent.mm:900:1 com.tencent.mobileqq:900:1"

# 白名单：不回收
WHITE="com.android.systemui"

# 主循环间隔（秒）
INTERVAL=10
```

### 参数说明

| 字段 | 说明 |
|---|---|
| `包名` | 应用包名，可用 `pm list packages` 查看 |
| `超时秒数` | 进入后台多少秒后回收，`900` = 15 分钟 |
| `是否保护` | `1` = 播放音频时跳过回收，`0` = 不检测 |
| `WHITE` | 空格分隔的包名列表，这些应用永不回收 |
| `INTERVAL` | 主循环检查间隔，默认 10 秒 |

修改后**重启设备**生效。

---

## 查看日志

```sh
su -c "cat /data/local/tmp/mem_recycle.log"
```

典型输出：

```
[11-29 09:42:10] v1.0 启动，回收列表: com.tencent.mm:900:1 ...
[11-29 10:15:33] 回收 com.tencent.mm（后台 901s，RSS=412560KB）
```

---

## 兼容性

| 项目 | 要求 |
|---|---|
| Root 方案 | KernelSU / Magisk |
| Android 版本 | 8.0 及以上 |
| 架构 | 通用（纯 shell，无二进制依赖） |

> **注意**：部分系统的省电策略会主动杀死后台进程，可能与本模块同时生效，属正常现象。

---

## 目录结构

```
mem_recycle/
├── module.prop      模块信息
├── config.conf      配置文件
├── service.sh       主服务
└── uninstall.sh     卸载清理
```

---

## 版本说明

本仓库开源的为 **基础实现版本**，仅包含后台超时回收核心逻辑。

完整版本包含子进程清理、缓存清理、暂停检测、游戏模式等更多能力，请从 **[Releases](../../releases)** 下载成品模块。

详细版本差异见 [CHANGELOG.md](CHANGELOG.md)。

---

## 卸载

在 KernelSU / Magisk 管理器中卸载模块并重启。

`uninstall.sh` 会自动清理 `/data/local/tmp/` 下的运行时文件。

---

## 许可

[MIT](LICENSE) © 2026 LM