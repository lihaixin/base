1. 测试互联网连接速度：使用命令行界面 (CLI) 测试你的互联网连接速度。
2. 使用 fast-cli：该工具通过调用 fast.com 的服务来测量下载和上传速度以及 ping 延迟。
3. 命令行界面：提供一个简单的命令行界面，允许用户通过终端快速测试互联网连接。
4. 这个工具完全用 JavaScript 编写，非常适合需要在脚本或自动化任务中集成互联网速度测试的用户。
```
docker pull lihaixin/fast-cli:latest
docker run --rm lihaixin/fast-cli:latest --upload
```
