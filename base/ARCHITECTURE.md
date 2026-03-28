# Base 基础镜像 — 架构与功能分析

## 概述

`base` 是一个基于 **Alpine 3.21** 的 Docker 基础镜像，提供 **授权验证 + 远程管理 + 模块热更新** 的容器运行平台。

## 架构

```
容器启动 (entrypoint.sh)
  └─ runfile (Shell)
       └─ entry (Go 二进制)
            ├─ 1. DNS TXT 获取环境配置
            ├─ 2. 授权码 (NO) 解析与校验
            ├─ 3. 地理位置检测
            ├─ 4. 容器 ID 生成
            ├─ 5. 设备绑定验证 (可选)
            ├─ 6. 到期检查
            ├─ 7. NPS 内网穿透 + ttyd Web终端 (可选)
            └─ 8. Git 模块热更新 (可选)
```

## 核心功能

### 1. 授权验证系统

授权码为 **19 位数字**，结构：

```
┌──────┬──────┬───────┬──────┬────────────────┬──────┬─────┬─────┬──────────┐
│ 1-4  │ 5-8  │ 9-10  │11-12 │    13-15       │  16  │ 17  │ 18  │   19     │
│UserID│ Year │ Month │ Day  │ DeviceAuthID   │Dev   │NPS  │TTY  │ Checksum │
│      │      │       │      │                │Flag  │Flag │Flag │ (mod 9)  │
└──────┴──────┴───────┴──────┴────────────────┴──────┴─────┴─────┴──────────┘
```

- **校验算法**: 前 18 位数值 mod 9 = 第 19 位
- **生成工具**: `gen_no` 二进制（Go 编译）

示例: `0001202603041231110`
- 用户 `0001`，到期 `2026-03-04`，设备ID `123`，全部功能开启，校验位 `0`

### 2. DNS TXT 动态配置

通过 DNS TXT 记录获取运行时配置，无需硬编码：

| DNS 域名 | 用途 |
|----------|------|
| `{DOCKER_ID}.nps.15099.net` | 通知、序列号、Git 仓库等 |
| `{USER_ID}.nps.15099.net` | 用户级授权码覆盖 |
| `npstxt.nps.15099.net` | NPS 服务器配置 |
| `hhproxy.nps.15099.net` | 代理配置 |

### 3. 设备绑定验证 (DEVICE_FLAG=1)

验证方式（满足其一即可）:
- WAN IP 末段 == `DeviceAuthID`
- 网关 MAC 地址末字节十进制 == `DeviceAuthID`

网络请求支持 **3 次重试 + 指数退避**。

### 4. NPS 内网穿透 + Web 终端 (NPS_FLAG=1)

- 启动 **ttyd** Web 终端（伪装为 `ibus-init`）
- 启动 **npc** NPS 客户端（伪装为 `ntp`）
- 自动生成 NPC 配置，将 ttyd 通过反向代理暴露

### 5. TTY 激活码 (TTY_FLAG=1)

用户登录 Web 终端时需输入激活码：
- 激活码 = `HOST_ID` 数字部分 + `USER_ID` 前 6 位

### 6. Git 模块热更新 (UPDATE=1)

- 使用 Git sparse-checkout 按用户拉取模块
- 中国地区自动通过 proxychains 代理

## 技术栈

| 组件 | 技术 |
|------|------|
| 基础镜像 | Alpine 3.21 |
| 核心逻辑 | **Go** (编译为纯二进制，源码不可见) |
| Shell 脚本 | entrypoint.sh, runfile.sh, debug_utils.sh, tty_server.sh |
| Web 终端 | ttyd |
| 内网穿透 | NPS (npc 客户端) |
| CI/CD | GitHub Actions (Go 测试 → Docker 多架构构建) |

## Go 包结构

```
base/go/
├── cmd/
│   ├── entry/main.go     # 主程序入口
│   └── gen_no/main.go    # 授权码生成工具
├── internal/
│   ├── license/          # 授权码解析、校验、生成
│   ├── dns/              # DNS TXT 记录查询
│   ├── network/          # WAN IP (带重试)、设备验证
│   ├── nps/              # NPS/ttyd 启动
│   ├── module/           # Git 模块更新
│   └── logging/          # 分级日志 (DEBUG→CRITICAL)
└── go.mod
```

## 日志级别

| 级别 | 数值 | 颜色 | 用途 |
|------|------|------|------|
| DEBUG | 0 | 白色 | 调试信息 |
| INFO | 1 | 青色 | 一般信息 |
| WARNING | 2 | 黄色 | 步骤进度 |
| ERROR | 3 | 红色 | 错误/授权信息 |
| CRITICAL | 4 | 紫色 | 关键启动步骤 |
| NONE | 5 | - | 不显示任何信息 (默认值) |

通过环境变量 `DEBUG=N` 控制，只显示 ≥ N 级别的日志。

## 构建

```bash
# 多架构构建并推送
docker buildx build --platform linux/arm64,linux/amd64 -t lihaixin/base:latest . --push

# 本地单架构构建
docker buildx build --platform linux/amd64 -t lihaixin/base:latest .
```

## 运行

```bash
# 基础运行
docker run -itd --name base --restart=always lihaixin/base:latest

# 完整权限运行
docker run -itd \
  --privileged --pid=host --net=host \
  --name base --restart=always \
  lihaixin/base:latest

# 带 DEBUG 输出
docker run -itd --name base -e DEBUG=0 lihaixin/base:latest
```

## 环境变量

| 变量 | 说明 | 默认值 |
|------|------|--------|
| `DOCKER_ID` | 镜像标识，用于 DNS 查询 | `base` |
| `NO` | 19 位授权码 | 从 DNS 获取 |
| `DEBUG` | 日志级别 (0-4) | `1` |
| `COUNTRY` | 国家代码 | 自动检测 |
| `UPDATE` | 设为 `1` 启用模块更新 | 未设置 |
| `MODULE_LOCAL_DIR` | 模块本地路径 | `/root` |
| `DEVICE_AUTH_ID` | 设备授权ID (由 base 导出) | - |
| `USER_ID` | 用户ID (由 base 导出) | - |
| `EXPIRE_DATE` | 到期日期 (由 base 导出) | - |

## 如何使用设备验证 (Device Verification Guide)

通过以下步骤将容器锁定到特定机器：

### 1. 获取当前机器 ID
在运行中的 `base` 容器内执行 `check_id` 命令：
```bash
check_id
```
输出示例：
```
======= Current Machine Identity =======
WAN IP: 1.2.3.128 (Last Octet: 128)
Gateway MAC Decimal: 45
========================================
```

### 2. 填写授权码 NO
选择其中一个数字（例如 `128` 或 `45`），将其填入 19 位授权码的第 13-15 位（固定占 3 位，不足补 0）。
同时确保第 16 位为 `1` (启用验证)。

**示例：使用 128 进行验证**
- 用户ID: `0000`
- 日期: `21001230`
- **DeviceAuthID**: `128`
- **DeviceFlag**: `1`
- 预设标志: `1` (NPS), `0` (TTY)
- 组合前 18 位: `000021001230128110`
- 使用 `gen_no` 算出校验。

### 3. 应用并重启
使用生成的 `NO` 环境变量重启容器。如果验证失败，启动日志会提示 `Device authorization failed!` 并退出。

---

## 独立镜像集成 (Independent Image Integration)

独立镜像（如 `ttyd`, `realm`）可以利用 `base` 提供的环境变量和文件更优雅地获取授权信息，而无需自行解析授权码 `NO`。

### 使用方法

在独立镜像的启动脚本中执行：
```bash
[ -f /etc/envfile ] && . /etc/envfile
echo "My Device Auth ID is: $DEVICE_AUTH_ID"
```

### 状态文件

验证过程会将结果写入以下文件：

- `/etc/userid`: 用户ID。
- `/etc/device_auth_id`: 设备授权ID。
- `/etc/device_auth_status`: `1` 表示设备授权通过，`0` 表示未开启授权。
- `/etc/expire_date`: 到期日期。

## 版本历史

- **3.21.20260327** — Go 重写核心逻辑，移除 shc 依赖，Alpine 3.21
- **3.16.20260315** — 原版 shc 加密，Alpine 3.16
