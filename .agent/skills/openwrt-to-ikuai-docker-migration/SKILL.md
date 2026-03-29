---
name: openwrt-to-ikuai-docker-migration
description: 将 OpenWrt 插件/服务迁移为适配爱快路由器的标准化 Docker 镜像。
---

# OpenWrt 插件迁移至爱快 Docker 规范 (AI Skill)

本 Skill 提供了一套标准化的工作流，用于将原生的 OpenWrt 插件（如 vlmcsd, ttyd, realm 等）迁移并封装为适配“爱快 (iKuai) 路由器”环境的 Docker 镜像，且必须遵循 `lihaixin/base` 架构规范。

## 如何调用本 Skill (How to Call)

当您需要启动新的迁移任务时，请直接向 AI 助手发出指令：

> **“请加载并执行 `openwrt-to-ikuai-docker-migration` 技能，帮我迁移 [插件名称]。”**

或者，在交流过程中，如果 AI 检测到您的意图是“为爱快路由器构建新的 Docker 镜像”，它应当自动参考本规范执行。

---

## 工作流阶段 (Workflow Phases)

### 1. 调研与核心组件识别
- **标准**：识别 LuCI App 背后的核心 C/Go/Rust 二进制程序（例如拿 `vlmcsd` 而不是 `luci-app-vlmcsd`）。
- **兼容性检查**：确保源码能够在 Alpine Linux 环境下编译（即支持 `musl` 库）。

### 2. 标准化 Docker 架构
- **基础镜像**：必须且统一使用 `lihaixin/base:latest`。
- **服务标识 (DOCKERID)**：在 Dockerfile 中明确定义 `ENV DOCKERID=[服务名]`，这是引导逻辑识别服务的唯一标识。
- **多阶段构建 (Multi-Stage Builds)**：
    - **编译阶段 (Builder Stage)**：使用对应的原生编译器镜像（如 `alpine:latest` 或 `golang:alpine`）从源码编译出静态二进制文件。
    - **发布阶段 (Final Stage)**：仅将编译出的二进制文件 `COPY` 到 `base` 极简镜像中，禁止携带编译工具。
- **启动命令**：使用 `CMD` 指令在前台运行服务（例如 `CMD ["vlmcsd", "-D", "-d", "-v"]`）。

### 3. 爱快路由器集成策略 (服务网络与协同)
旨在实现“接入即激活/可用”的自动化体验：
- **DNS 反向代理**：在文档中明确引导用户将服务特定的主机名（如 `vlmcsd`）解析到容器 IP。
- **DHCP 协同**：引导用户在爱快 DHCP 设置中配置 `域名 (Option 15)` 为 `lan`，确保局域网搜索后缀匹配。
- **端口管理**：明确服务所需端口，并注明是否需要 `network_mode: host` 以获得最佳性能。

### 4. 文档编写标准
- **结构框架**：严格遵循仓库的 `DOCS_TEMPLATE.md` 模板章节（注：已根据最新反馈移除“其他设置”章节）。
- **配置风格**：在编写 `Docker Compose` 示例时，应优先参考 **根目录 `README.md`** 和 **最新成功的子项目 (如 KMS)** 的配置实践：
    - 优先推荐 `network_mode: host` 和 `privileged: true` 以确保与 `base` 基础镜像验证逻辑的最佳兼容性。
    - 根据项目特性补充爱快特有的配置指导（如 DNS/DHCP）。
- **同步要求**：必须同时维护 `README.md` (英) 和 `README_ikuaiapp.md` (中) 以适配双账号分发。
- **核心原则**：去背景化，不提及 `base` 镜像内部变量，突出官方项目地址。

### 5. 自动化构建与发布
- **GitHub Actions**：在 `.github/workflows/` 下创建对应的 `Auto-Docker-Build-[服务名].yml`。
- **多架构支持**：默认构建并发布 `amd64` 和 `arm64` 两个平台的镜像。
- **双账号分发**：同步推送到 `lihaixin` 和 `ikuaiapp` 两个 Docker Hub 空间。

---

## 示例 (Usage Example)
**用户指令**：“我想把 TTYD 插件迁移到爱快里。”
**AI 执行逻辑**：
1. 查找 `ttyd` 源码地址：https://github.com/tsl0922/ttyd
2. 编写基于 `lihaixin/base` 和 `musl` 编译的多阶段 Dockerfile。
3. 按照爱快集成策略，编写 DNS 指引：解析 `ttyd.lan` 到容器。
4. 生成标准的双语 README 和 GitHub Workflow。
