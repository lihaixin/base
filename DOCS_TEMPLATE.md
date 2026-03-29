# 独立镜像文档编写规范 (Documentation Templates for Independent Images)

为了保持仓库中所有独立镜像（Independent Images）文档的一致性，请后续开发者参考以下模版编写该目录下的 `README.md` 和 `README_ikuaiapp.md`。

## ⚠️ 编写准则 (Guidelines)
- **去背景化**：在独立镜像的介绍中，**不要提及** `lihaixin/base` 或底层的验证逻辑。
- **隐藏内部变量**：不要在文档中提供 `DEBUG`、`UPDATE`、`BASE` 等基础镜像内部变量。这些变量仅供特定开发/运维人员使用。
- **突出官方**：项目介绍应引用官方仓库的描述，并提供官方 GitHub 链接。
- **Compose 纯净性**：在 `docker-compose.yml` 示例中，仅保留运行该镜像所必需的变量（如 `NO`）和应用自身的变量。

---

## 1. README.md (英文模版)
**用途**：主要用于 Docker Hub `lihaixin/...` 镜像页面的展示。
**要求**：使用**英文**书写，内容仅保留“项目介绍”和“tacks用法”。

### [README.md 模版开始]
```markdown
# [Project Name: e.g. TTYD Service]

[Brief introduction: What this service does, what features it provides. Use official project description.]

Official Website: [Link to official GitHub or website]

## 🚀 Docker Compose Usage

To deploy this service using portainer `stacks`, create a `tacks` file with the following configuration:

```yaml
version: '3.8'

services:
  [service-name]:
    image: lihaixin/[image-name]:latest
    container_name: [container-name]
    restart: always
    # network_mode: "host"
    # privileged: true
    environment:
      - NO="" # Authorization code (Leave empty for automatic online fetching)
      # - [APP_SPECIFIC_VAR]=[value]
    networks:
      vlan:
        ipv4_address: 172.19.0.1             # 修改不同的IP【*】
networks:
  vlan:
    external: true
```

### [README.md 模版结束]

---

## 2. README_ikuaiapp.md (中文模版)
**用途**：主要用于 Docker Hub `ikuaiapp/...` 镜像页面的展示。
**要求**：使用**中文**书写，内容仅保留“项目介绍”和“stacks用法”。

### [README_ikuaiapp.md 模版开始]
```markdown
# [项目名称：例如 TTYD 服务]

[简要介绍：这个服务的作用、功能特点等。建议引述官方项目说明。]

官方项目地址：[此处填入官方 GitHub 或官网链接]

## 🚀 Docker Compose 使用示例

推荐使用 `portainer` 进行部署 管理。创建一个 `stacks` 填入以下配置：

```yaml
version: '3.8'

services:
  [服务名]:
    image: ikuaiapp/[镜像名]:latest
    container_name: [容器名]
    restart: always
    # network_mode: "host"
    # privileged: true
    environment:
      - NO="" # 授权码 (留空则由系统在线自动获取)
      # - [应用专用变量]=[值]
    networks:
      vlan:
        ipv4_address: 172.19.0.1             # 修改不同的IP【*】
networks:
  vlan:
    external: true
```

##  其他设置

### [README_ikuaiapp.md 模版结束]
