# 1. 把你原本要展示的内容封装成一个函数
show_welcome() {
    echo -e -n '\E[1;34m'
    figlet -k -f big -c -m-1 -w 120 "Welcome `hostname`"
    echo " # ------------------------------------------------------------------------------------------------ #"
    echo " # `cat /tmp/npsnotice 2>/dev/null` 容器ID: `cat /etc/dockerid 2>/dev/null` "
    echo " # 查看IP    输入 <proxyip> "
    echo " # 测试速度   输入 <proxyspeed> "
    echo " # 重启程序   输入 <proxyreboot> "
    echo " # 切换成中文界面   输入 <uicn> "
    echo " # 切换成英文界面   输入 <uien> "
    echo " # ------------------------------------------------------------------------------------------------ #"
    
    if [ -f "/etc/tty" ]; then
        /usr/bin/tty_server.sh
    fi
    echo -e -n '\E[1;34m'
    echo -e '\E[0m'
}

# 2. 正常情况下登录先展示一次（照顾不是从 Portainer 进来的用户，比如原生 docker exec）
show_welcome

# 3. 定义一个一次性的拦截函数，专门对付 Portainer
portainer_hack() {
    command clear           # 执行系统真正的清屏动作
    show_welcome            # 补刷我们的欢迎信息
    unalias clear 2>/dev/null # 卸磨杀驴：取消 clear 别名，恢复正常功能
}

# 4. 拦截 clear 命令
alias clear='portainer_hack'
这样改的最终效果：
如果你用原生终端 (docker exec) 进容器：正常打印欢迎语。如果随后你手动敲 clear，屏幕会被清空，同时补刷一次欢迎语，然后拦截器失效。之后再敲 clear 就是纯净的清屏。

如果你用 Portainer 进容器：Portainer 连上后，盲发一串初始化命令。发到最后的 clear\n 时，触发拦截器 -> 屏幕清空 -> 补刷欢迎语 -> 拦截器自毁。你看到的直接就是一个带有漂亮欢迎菜单的整洁终端，且后续完全不影响你正常使用 clear