package main

import (
	"fmt"
	"os"
	"os/exec"
	"os/signal"
	"syscall"
	"time"
)

func main() {
	// Add paths
	err := os.Setenv("PATH", "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin")
	if err != nil {
		fmt.Printf("Failed to set PATH: %v\n", err)
	}

	baseEnv := os.Getenv("BASE")

	var runfileCmd *exec.Cmd
	// 1. 如果不禁用 base 核心进程，则在后台启动 runfile
	if baseEnv != "me" {
		runfileCmd = exec.Command("runfile")
		runfileCmd.Stdout = os.Stdout
		runfileCmd.Stderr = os.Stderr
		if err := runfileCmd.Start(); err != nil {
			fmt.Printf("Failed to start runfile: %v\n", err)
		}
	}

	// 2. 检查是否有 CMD 传参
	var childCmd *exec.Cmd
	args := os.Args[1:]
	
	if len(args) > 0 {
		// 有传递参数，作为命令执行
		childCmd = exec.Command(args[0], args[1:]...)
		childCmd.Stdout = os.Stdout
		childCmd.Stderr = os.Stderr
		childCmd.Stdin = os.Stdin
		if err := childCmd.Start(); err != nil {
			fmt.Printf("Failed to start CMD: %v\n", err)
		}
	}

	// 3. 阻塞等待或捕获信号
	sigs := make(chan os.Signal, 1)
	signal.Notify(sigs, syscall.SIGINT, syscall.SIGTERM)

	if childCmd == nil {
		// 没有命令参数，保持常驻 (类似 sleep infinity)
		select {
		case <-sigs:
		}
	} else {
		// 子进程运行中，等待它退出或者接收到信号
		done := make(chan error, 1)
		go func() {
			done <- childCmd.Wait()
		}()

		select {
		case <-sigs:
		case <-done:
		}
	}

	fmt.Println("Caught termination signal, shutting down...")

	// 优雅终止后台和前台的子进程
	if runfileCmd != nil && runfileCmd.Process != nil {
		// 忽略错误，可能已经退出
		_ = runfileCmd.Process.Signal(syscall.SIGTERM)
	}
	if childCmd != nil && childCmd.Process != nil {
		_ = childCmd.Process.Signal(syscall.SIGTERM)
	}
	
	// 给点时间让子进程清理资源并优雅退出
	time.Sleep(1 * time.Second)
}
