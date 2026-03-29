---
name: ikuai-docker-standardization
description: 对现有的独立 Docker 项目进行标准化重构，以适配 lihaixin/base 镜像架构及 ikuaiapp 发布规范。
---

# iKuai Docker 镜像标准化重构规范 (AI Skill)

本 Skill 用于将仓库中现有的独立服务镜像（如 `sing-box`, `realm`, `ttyd` 等）进行标准化重构。核心目标是简化子镜像逻辑，隐藏底层验证机制，并确保在 Monorepo（单代码库）结构下的文档与 CI/CD 兼容性。

## 调用指南 (How to Call)

当需要对现有项目进行规范化调整时，请发出指令：

> **“请执行 `ikuai-docker-standardization` 技能，重构 [项目名称] 目录。”**

---

## 核心重构准则 (Core Principles)

1. **入口隐藏原则**：严禁在子镜像的 `Dockerfile` 或脚本中显式调用 `entry` 或 `runfile`。底层验证由 `base` 镜像自动接管。
2. **纯净启动原则**：子镜像应仅通过 `CMD` 指令提供程序的原生启动命令。
3. **Monorepo 收敛原则**：子项目目录下不应保留 `.git` 或 `.github` 文件夹，所有的 CI/CD 工作流必须收敛到根目录 `.github/workflows/`。

---

## 执行步骤 (Implementation Steps)

### 1. 环境清理
- **动作**：进入子项目目录，执行 `rm -rf .git .github/`。
- **目的**：消除嵌套仓库冲突，确保根目录 Git 能够统一追踪。

### 2. 启动脚本重构 (`entrypoint.sh` -> `run.sh`)
- **更名**：建议将 `entrypoint.sh` 更名为 `run.sh`（或 `start.sh`），并移动到 `/usr/local/bin/`。
- **代码修整**：
    - **移除** `entry || exit 1` 或类似的初始化验证调用。
    - **保留** 必要的环境配置、模板渲染（如 `envsubst`）及程序启动逻辑。
    - **末尾** 必须使用 `exec` 启动主程序，以确保信号能够被正确转发。

### 3. Dockerfile 规范化
- **基础镜像**：指定具体版本，如 `FROM lihaixin/base:3.21.xxxxxxxx`。
- **入口指令**：
    - **删除** `ENTRYPOINT` 指令。
    - **添加** `CMD ["/usr/local/bin/run.sh"]`（或容器启动原生命令）。
- **依赖优化**：
    - **检查重复**：对比 `base/Dockerfile`，移除子镜像中重复安装的包（如 `curl`, `bash`, `tzdata` 等）。
    - **层级合并**：将所有的 `apk add` 合并为单一层，并修正为 `ENV key=value` 的现代化格式。

### 4. 文档标准化
- **更名**：将 `README_ikuai.md` 重命名为 `README_ikuaiapp.md`。
- **内容要求**：
    - 使用中文编写。
    - 提供标准的 `docker-compose.yml` 部署示例。
    - 包含关键环境变量表格。

### 5. CI/CD 迁移与适配
- **位置**：在根目录 `.github/workflows/` 下创建/移动 `Auto-Docker-Build-[服务名].yml`。
- **路径修正**：
    - 更新 `on: push: paths:` 以包含子目录路径。
    - 在运行步骤中，将 `context` 指向子目录。
    - 修正 `Dockerfile` 和 `readme-filepath` 的相对路径。
- **双账户**：确保逻辑中包含向 `lihaixin` 和 `ikuaiapp` 两个 Docker Hub 账户的推送和 Description 同步。

---

## 验证清单 (Checklist)

- [ ] `run.sh` 中不含 `entry` 字符串。
- [ ] `Dockerfile` 中没有 `ENTRYPOINT`。
- [ ] `README_ikuaiapp.md` 文件名及内容正确。
- [ ] 根目录工作流文件已就绪且路径经过 `find` 确认。
- [ ] 本地 `docker build` 能够通过语法校验。
