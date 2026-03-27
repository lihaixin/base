# Docker Images Builder & Distributor

本文档所在的仓库主要用于统一管理、自动化构建以及跨账户分发 Docker 镜像。仓库利用 GitHub Actions 驱动 CI/CD，将各个应用的 Dockerfile 自动化转换为多架构镜像并发布到云端。

## 🎯 镜像分发策略

所有构建的镜像均会同时被分发至 Docker Hub 上的两个不同账户：
- **`lihaixin`**：个人主账户。
- **`ikuaiapp`**：项目专属账户。

无论您从哪个 namespace 提取镜像（例如 `lihaixin/base` 或 `ikuaiapp/base`），您获取到的镜像内容和版本标签均保持完全一致。

## 🏗️ 目录结构与镜像依赖关系

本仓库采用扁平化多目录结构，每个顶级文件夹均代表一个独立的 Docker 镜像项目。

### 1. 基础镜像：`base/`
- **作用**：此目录存放核心基础镜像的构建逻辑。
- **依赖**：它是本仓库中绝大部分其他服务的基础环境。
- **产物**：构建为 `lihaixin/base` 与 `ikuaiapp/base`。

### 2. 独立服务镜像：如 `realm/`、`openclaw/` 等
- **作用**：每个文件夹提供特定应用或服务的容器化封装。
- **依赖引用**：除非在 `Dockerfile` 中进行特殊声明，否则默认以 `lihaixin/base` 作为底层基础镜像。
- **默认执行逻辑**：所有的独立服务镜像，默认都会调用 `base` 镜像里的 `entry` 程序。如果需要关闭该基础 `entry` 程序的默认调用，可以通过设置环境变量 `BASE=me` 来实现。

## ⚙️ 自动化工作流与文档同步

### 独立自动化构建
每一个独立服务都在 `.github/workflows/` 下拥有其专属的 GitHub Actions 工作流文件。一旦有代码推送，工作流将自动构建多架构镜像并推送到 Docker Hub。

### Docker Hub 主页说明（Description）机制
针对不同账户的 Docker Hub 主页展示，采用了以下的同步策略：
- **默认/个人账户 (`lihaixin/...`)**：自动同步并展示 `README.md`。
- **项目账户 (`ikuaiapp/...`)**：系统会自动读取并同步该目录下的 `README_ikuaiapp.md` 文件至 Docker Hub，以便对展示主页进行分别自定义。

## ⚠️ 镜像版本规范

**重要规则**：不管是基础镜像，还是独立镜像，以及引用镜像，**都必须指定具体的镜像版本**。

## ⚠️ 独立镜像编写规范

**重要规则**：为了对其他使用者隐藏底层的核心验证机制，**在编写基于 `base` 的独立服务镜像（如 `ttyd`, `realm` 等）时，严禁在此类镜像的 `Dockerfile` 或脚本中显式调用 `entry / runfile`，且不应编写自定义的 `entrypoint.sh`。**
子镜像只需利用标准的 `CMD` 指令提供程序的原生启动命令即可（例如 `CMD ["sh", "-c", "myapp"]`）。基础镜像的入口脚本会自动在后台静默运行核心验证逻辑并接管前台信号，使得外部在查阅子镜像源码时只会看到纯粹干净的应用启动指令，完全无法察觉底层调用。

## 🚀 Docker Compose 使用示例

对于 `ikuaiapp` 命名空间下的镜像，推荐使用 `docker-compose` 进行部署和统一管理。以下是基于 `ikuaiapp/base` 镜像的通用示例：

首先，创建一个 `docker-compose.yml` 文件：

```yaml
version: '3.8'

services:
  base:
    image: ikuaiapp/base:latest
    container_name: base
    restart: always
    privileged: true
    pid: "host"
    network_mode: "host"
    environment:
      - DEBUG=4
```

然后，在该文件所在目录下执行以下命令启动服务：

```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*
