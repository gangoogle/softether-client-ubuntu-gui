#!/bin/bash

# SoftEther VPN Client GUI 停止脚本

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   停止 SoftEther VPN Client GUI 服务器                    ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

PID_FILE=".gui-server.pid"

# 方法1: 通过PID文件停止
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p $PID > /dev/null; then
        echo "找到运行中的服务器进程 (PID: $PID)"
        echo "正在停止..."
        kill $PID
        
        # 等待进程结束
        for i in {1..10}; do
            if ! ps -p $PID > /dev/null; then
                break
            fi
            sleep 0.5
        done
        
        # 强制终止
        if ps -p $PID > /dev/null; then
            echo "进程未响应，强制终止..."
            kill -9 $PID
        fi
        
        echo "✅ 服务器已停止"
        rm -f "$PID_FILE"
        exit 0
    else
        echo "⚠️  PID文件存在但进程不存在"
        rm -f "$PID_FILE"
    fi
fi

# 方法2: 通过端口查找并停止
PORT=8888
PIDS=$(lsof -ti:$PORT 2>/dev/null)

if [ -n "$PIDS" ]; then
    echo "在端口 $PORT 上找到以下进程:"
    echo "$PIDS"
    echo ""
    read -p "是否停止这些进程？(y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "$PIDS" | xargs kill
        sleep 1
        
        # 检查是否还在运行
        if lsof -ti:$PORT >/dev/null 2>&1; then
            echo "进程未响应，强制终止..."
            echo "$PIDS" | xargs kill -9
        fi
        
        echo "✅ 服务器已停止"
    else
        echo "已取消"
    fi
else
    echo "ℹ️  未找到运行中的GUI服务器"
    echo "   端口 $PORT 没有被占用"
fi

echo ""
