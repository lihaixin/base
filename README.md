# Docker Images Builder & Distributor

本文档所在的仓库主要用于统一管理、自动化构建以及跨账户分发 Docker 镜像。仓库利用 GitHub Actions 驱动 CI/CD，将各个应用的 Dockerfile 自动化转换为多架构镜像并发布到云端。

## 🎯 镜像分发策略 (Distribution Strategy)

所有构建的镜像均会同时被分发（Push）至 Docker Hub 上的两个不同账户：
- **`lihaixin`**：个人主账户。
- **`ikuaiapp`**：项目专属账户。

无论您从哪个 namespace 提取镜像（例如 `lihaixin/base` 或 `ikuaiapp/base`），您获取到的镜像内容和版本标签均保持完全一致。

## 🏗️ 目录结构与镜像依赖关系 (Repository Structure)

仓库采用扁平化的多目录结构，每一个顶级文件夹均代表一个独立的 Docker 镜像项目。

### 1. 基础镜像：`base/`
- **作用**：此目录存放核心基础镜像的构建逻辑。
- **依赖**：它是本仓库中绝大部分其他服务的基础环境。
- **产物**：构建为 `lihaixin/base` 与 `ikuaiapp/base`。

### 2. 独立服务镜像：如 `realm/`、`openclaw/` 等
- **作用**：每个文件夹提供特定应用或服务的容器化封装。
- **依赖引用**：除非在 `Dockerfile` 中进行特殊声明，否则这些应用镜像默认均以 `lihaixin/base` 作为底层基础镜像运行构建。

## ⚙️ 自动化工作流与文档同步 (CI/CD & Documentation)

### 独立自动化构建
每一个独立服务都在 `.github/workflows/` 下拥有其专属的 GitHub Actions 工作流文件。
> 例如：`realm` 目录对应的工作流为 `.github/workflows/Auto-Docker-Build-realm.yml`。

工作流会监听对应目录的代码变更，一旦有推送操作发生，就会分别向 `lihaixin` 和 `ikuaiapp` 两个账户分别打包推送镜像。

### Docker Hub 主页说明（Description）机制
为了适应不同账户下的展示需求，针对仓库说明页面的同步策略采取了特殊设计：
- **默认/个人账户 (`lihaixin/...`)**：自动拉取并展示各级目录下的 `README.md`。
- **项目账户 (`ikuaiapp/...`)**：系统会自动读取并同步该目录下的 `README_ikuaiapp.md` 文件至 Docker Hub，这允许两个账户的展示主页能被分别自定义控制。

---
*Powered by GitHub Actions*