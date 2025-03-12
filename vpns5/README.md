# 爱快 Docker Socks5插件

## 用法
1. 爱快 Docker 管理界面直接下载`ikuaiapp/vpns5`容器镜像
2. 添加这四个变量 S5IP S5PORT S5USER S5PASSWD,对应于socks5 代理IP 代理端口 代理用户名 代理密码
3. 导航到【网络设置】【VPN客户端】添加一条L2TP连接: IP: 容器IP 帐号: ikuai  密码: ikuai
4. 导航到【流控分流】【端口分流】添加一个客户端进行分流 
