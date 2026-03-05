## realm 介绍
realm 是一个基于 Rust 编写的高性能、轻量级网络转发工具。它具备以下特点：

- **高性能**：利用 Rust 的内存安全和零成本抽象，提供极低延迟的转发性能。
- **配置简单**：支持环境变量及配置文件，上手极快。
- **功能丰富**：支持 TCP/UDP 转发、多端口批量转发、端口段映射等功能。
- **跨平台**：可以在多种操作系统和架构（如 x86, ARM）上顺畅运行。

| 特性 | realm | nftables |
| :--- | :--- | :--- |
| **开发语言** | Rust | C |
| **运行层级** | 用户态 (User Space) | 内核态 (Kernel Space) |
| **易用性** | 极简，支持单条命令/配置 | 较复杂，需掌握特定语法 |
| **跨平台** | 支持 Linux, Windows, macOS | 仅限 Linux |
| **功能聚焦** | 专门的网络转发 | 全能型防火墙、路由、转发 |
| **性能损耗** | 极低 (零成本抽象) | 理论最低 (由于在内核处理) |

## docker run

### 单端口转发
```
docker run -d --net=host --name=sh-us-mk \
--restart=always \
-e TYPE=realm \
-e LISTEN="0.0.0.0:11194" \
-e REMOTE="dc.decodo.com:11194" \
lihaixin/realm
```

### 多端口批量转发 

端口10030至10050 转发到dc.decodo.com 主机10030至10050端口
```bash
docker run -d --net=host --name=sh-us-mk \
--restart=always \
-e TYPE=realm \
-e LISTEN="0.0.0.0:10030-10050" \
-e REMOTE="dc.decodo.com:10030-10050" \
lihaixin/realm
```

## Docker Compose 部署

### 单端口转发
```yaml
services:
  realm:                                                # 用于把海外代理转发到小黑盒子里面，加速调用
    image: lihaixin/realm:latest
    restart: unless-stopped                             # unless-stopped  always  
    network_mode: host
    environment:
      TYPE: realm
      LISTEN: 0.0.0.0:10030                             
      REMOTE: dc.decodo.com:10030                       
```

### 多端口批量转发
端口10030至10050 转发到dc.decodo.com 主机10030至10050端口
```yaml
services:
  realm:                                                # 用于把海外代理转发到小黑盒子里面，加速调用
    image: lihaixin/realm:latest
    restart: unless-stopped                             # unless-stopped  always  
    network_mode: host
    environment:
      TYPE: realm
      LISTEN: 0.0.0.0:10030-10050                            
      REMOTE: dc.decodo.com:10030-10050  


```
