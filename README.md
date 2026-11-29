# Memory Recycle

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-Android%208.0%2B-green.svg)
![Root](https://img.shields.io/badge/Root-KernelSU%20LKM-orange.svg)
![Release](https://img.shields.io/badge/Release-v6.2-brightgreen.svg)

围绕**红魔（RedMagic / nubia）系列**开发的内存回收模块。

接管系统的内存处理策略，针对部分国产应用在后台持续占用内存、越积越多的问题，按设定规则主动回收，降低后台内存压力与待机耗电。

> **开发基准环境：KernelSU LKM 模式下的临时 Root（内核漏洞提权）。**
>
> ⚠️ 永久性 Root 管理器**未做测试**；⚠️ 暂不支持荣耀（HONOR）系列设备。
> 详见[兼容性说明](#兼容性说明)。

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
2. 在 KernelSU 管理器中**从本地安装**
3. 重启设备

安装后模块会随系统启动自动运行。

---

## 兼容性说明

### ✅ 明确支持

| 项目 | 说明 |
|---|---|
| **红魔 / nubia 系列** | 本模块的开发基准设备，优先适配 |
| **Root 形态** | **KernelSU LKM 模式（内核漏洞提权获取的临时 Root）** |
| Android 版本 | 8.0 及以上 |
| 处理器架构 | 通用（纯 shell，无二进制依赖） |

### ⚠️ 未测试

| 项目 | 说明 |
|---|---|
| **永久性 Root 管理器** | 包括 Magisk、KernelSU GKI 刷入内核、APatch 等**持久化 Root 方案，均未做测试**。<br>理论上模块仅依赖标准 Android Shell 命令与 `/proc` 接口，不涉及 Root 实现细节，应可运行；但**未经实机验证，效果不保证**。 |
| 其他品牌设备 | 部分厂商的系统省电策略会主动杀死后台进程，可能与模块同时生效；部分厂商 `cgroup.freeze` 实现存在差异，可能导致冻结保护不生效。**能跑，但效果不保证与红魔一致。** |

### ❌ 暂不支持

| 项目 | 原因 |
|---|---|
| **荣耀（HONOR）系列** | 系统内存管理与进程冻结机制与红魔差异较大，当前版本未做适配，**不建议安装** |
| 非 Android 设备 | 结构不适用 |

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

在 KernelSU 管理器中卸载模块并重启。

`uninstall.sh` 会自动清理 `/data/local/tmp/` 下的运行时文件。

---

## 反馈

遇到问题请使用 [Issue 模板](../../issues/new/choose) 提交，并附上设备型号、Android 版本、Root 形态与版本、相关日志。

---

## 许可

[MIT](LICENSE) © 2026 LM

---

## 相关项目

本模块与下列项目同属 **KernelSU LKM 提权（内核漏洞提权获取的临时 Root）** 系列，均围绕红魔 / nubia 设备开发：

| 项目 | 说明 |
|---|---|
| [device_spoof](https://github.com/LingMeng0001/android-device-spoof) | 机型伪装模块。通过 resetprop 在内存中改写设备属性，不写分区、重启自动还原 |
