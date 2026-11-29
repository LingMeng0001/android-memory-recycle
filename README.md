# Memory Recycle

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-Android%208.0%2B-green.svg)
![Root](https://img.shields.io/badge/Root-KernelSU%20LKM-orange.svg)
![Release](https://img.shields.io/badge/Release-v6.2-brightgreen.svg)

面向红魔（RedMagic / nubia）系列设备的内存回收模块。

模块接管系统的应用生命周期事件，对进入后台后持续占用内存的应用按配置规则执行回收，降低后台内存占用与待机功耗。

> **开发基准环境**：KernelSU LKM 模式（内核漏洞提权获得的临时 Root）。
>
> 永久性 Root 管理器未做测试；暂不支持荣耀（HONOR）系列设备。
> 详见[兼容性说明](#兼容性说明)。

---

## 功能

| 功能 | 说明 |
|---|---|
| 后台超时回收 | 应用进入后台超过设定时长后执行回收 |
| 前台计时重置 | 应用回到前台时计时归零 |
| 播放保护 | 检测到音频播放时跳过回收，可关闭 |
| 白名单 | 指定应用永不回收 |
| 单实例保护 | 避免重复启动产生多份进程 |
| 日志轮转 | 日志达到 256 KB 时截断，限制存储占用 |

---

## 安装

1. 下载 [Releases](../../releases) 中的 `mem_recycle_*.zip`
2. 在 KernelSU 管理器中从本地安装
3. 重启设备

安装完成后模块随系统启动自动运行。

---

## 兼容性说明

### 明确支持

| 项目 | 说明 |
|---|---|
| 红魔 / nubia 系列 | 本模块的开发基准设备，优先适配 |
| Root 形态 | KernelSU LKM 模式（内核漏洞提权获得的临时 Root） |
| Android 版本 | 8.0 及以上 |
| 处理器架构 | 通用，纯 shell 实现，无二进制依赖 |

### 未测试

| 项目 | 说明 |
|---|---|
| 永久性 Root 管理器 | Magisk、KernelSU GKI 内核刷入、APatch 等持久化方案均未实机验证 |
| 其他品牌设备 | 部分厂商的系统省电策略会主动终止后台进程，与模块回收逻辑并行生效；部分厂商 `cgroup.freeze` 实现存在差异，可能导致冻结保护失效 |

> 上述环境理论上可运行：模块仅依赖标准 Android Shell 命令与 `/proc` 接口，不涉及 Root 实现细节。但未经实机验证，实际效果不保证。

### 暂不支持

| 项目 | 原因 |
|---|---|
| 荣耀（HONOR）系列 | 系统内存管理与进程冻结机制与红魔差异较大，当前版本未适配 |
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
| 包名 | 应用包名，可用 `pm list packages` 查看 |
| 超时秒数 | 进入后台多少秒后回收，`900` 对应 15 分钟 |
| 是否保护 | `1` 表示播放音频时跳过回收，`0` 表示不检测 |
| `WHITE` | 空格分隔的包名列表，列出的应用永不回收 |
| `INTERVAL` | 主循环检查间隔，默认 10 秒 |

配置修改后需重启设备生效。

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

本仓库开源的是基础实现版本，仅包含后台超时回收的核心逻辑。

完整版本包含子进程清理、缓存清理、暂停检测、游戏模式等能力，可从 [Releases](../../releases) 下载。

版本差异见 [CHANGELOG.md](CHANGELOG.md)。

---

## 卸载

在 KernelSU 管理器中卸载模块并重启设备。

`uninstall.sh` 会清理 `/data/local/tmp/` 下的运行时文件。

---

## 反馈

问题请通过 [Issue 模板](../../issues/new/choose) 提交，附设备型号、Android 版本、Root 形态与版本、相关日志。

---

## 许可

[MIT](LICENSE) © 2026 LM

---

## 相关项目

同类项目均基于 KernelSU LKM 提权（内核漏洞提权获得的临时 Root），面向红魔 / nubia 设备开发：

| 项目 | 说明 |
|---|---|
| [device_spoof](https://github.com/LingMeng0001/android-device-spoof) | 机型伪装模块。通过 resetprop 在内存中改写设备属性，不写分区，重启自动还原 |
