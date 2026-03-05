# fast-cli

使用 [fast.com](https://fast.com) 服务在命令行中测试你的互联网下载和上传速度。

## 主要功能

- **快速准确**：通过 Netflix 的 fast.com 服务进行实时测速。
- **简单易用**：一键式操作，无需复杂配置。
- **详细信息**：不仅可以测下载速度，还能测上传速度和 Ping 延迟。
- **灵活输出**：支持标准输出、单行输出以及 JSON 格式输出，方便集成到脚本中。
- **Docker 支持**：提供现成的 Docker 镜像，无需在本地安装 Node.js 环境。

## 常用命令参数

| 参数 | 缩写 | 说明 |
| :--- | :--- | :--- |
| `--upload` | `-u` | 同时测量上传速度 |
| `--json` | `-j` | 以 JSON 格式输出结果 |
| `--single-line`| `-s` | 在单行中显示结果 |
| `--timeout` | `-t` | 设置测速超时时间（毫秒） |
| `--help` | `-h` | 显示帮助信息 |

## 使用示例

### 直接运行 (默认测下载速度)
```bash
docker run --rm lihaixin/fast-cli:latest
```

### 同时测试下载和上传速度
```bash
docker run --rm lihaixin/fast-cli:latest --upload
```

### 以 JSON 格式输出 (适合脚本自动化)
```bash
docker run --rm lihaixin/fast-cli:latest --json
```

### 设置超时时间
```bash
docker run --rm lihaixin/fast-cli:latest --timeout 30000
```

---

## 开发者说明

该工具由 JavaScript 编写，底层依赖 Puppeteer 进行网页自动化测速。

### 本地构建镜像
如果你想根据自己的需求修改 Dockerfile，可以运行以下命令进行本地构建：
```bash
docker build -t lihaixin/fast-cli .
```
